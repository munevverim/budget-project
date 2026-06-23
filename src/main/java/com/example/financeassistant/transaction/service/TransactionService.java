package com.example.financeassistant.transaction.service;

import com.example.financeassistant.account.entity.Account;
import com.example.financeassistant.account.repository.AccountRepository;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.category.repository.CategoryRepository;
import com.example.financeassistant.common.exception.BadRequestException;
import com.example.financeassistant.common.exception.ResourceNotFoundException;
import com.example.financeassistant.budget.entity.Budget;
import com.example.financeassistant.budget.repository.BudgetRepository;
import com.example.financeassistant.notification.entity.Notification;
import com.example.financeassistant.notification.repository.NotificationRepository;
import com.example.financeassistant.transaction.dto.TransactionRequest;
import com.example.financeassistant.transaction.dto.TransactionResponse;
import com.example.financeassistant.transaction.entity.Transaction;
import com.example.financeassistant.transaction.entity.TransactionType;
import com.example.financeassistant.transaction.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import jakarta.persistence.criteria.Predicate;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class TransactionService {

    private final TransactionRepository transactionRepository;
    private final AccountRepository accountRepository;
    private final CategoryRepository categoryRepository;
    private final BudgetRepository budgetRepository;
    private final NotificationRepository notificationRepository;

    public Page<TransactionResponse> getTransactions(
            User user,
            LocalDate startDate,
            LocalDate endDate,
            TransactionType type,
            Long categoryId,
            Long accountId,
            Pageable pageable
    ) {
        Specification<Transaction> spec = (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            predicates.add(cb.equal(root.get("user"), user));

            if (startDate != null) {
                predicates.add(cb.greaterThanOrEqualTo(root.get("transactionDate"), startDate));
            }
            if (endDate != null) {
                predicates.add(cb.lessThanOrEqualTo(root.get("transactionDate"), endDate));
            }
            if (type != null) {
                predicates.add(cb.equal(root.get("type"), type));
            }
            if (categoryId != null) {
                predicates.add(cb.equal(root.get("category").get("id"), categoryId));
            }
            if (accountId != null) {
                predicates.add(cb.or(
                        cb.equal(root.get("account").get("id"), accountId),
                        cb.equal(root.get("targetAccount").get("id"), accountId)
                ));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };

        return transactionRepository.findAll(spec, pageable).map(TransactionResponse::fromEntity);
    }

    @Transactional
    public TransactionResponse createTransaction(TransactionRequest request, User user) {
        Account account = accountRepository.findByIdAndUser(request.getAccountId(), user)
                .orElseThrow(() -> new ResourceNotFoundException("Hesap bulunamadı: " + request.getAccountId()));

        Category category = null;
        if (request.getCategoryId() != null) {
            category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Kategori bulunamadı: " + request.getCategoryId()));
        }

        Account targetAccount = null;
        if (request.getType() == TransactionType.TRANSFER) {
            if (request.getTargetAccountId() == null) {
                throw new BadRequestException("Transfer işlemi için alıcı hesap belirtilmelidir.");
            }
            targetAccount = accountRepository.findByIdAndUser(request.getTargetAccountId(), user)
                    .orElseThrow(() -> new ResourceNotFoundException("Alıcı hesap bulunamadı: " + request.getTargetAccountId()));
            if (account.getId().equals(targetAccount.getId())) {
                throw new BadRequestException("Aynı hesaba transfer yapılamaz.");
            }
        }

        Transaction transaction = Transaction.builder()
                .account(account)
                .type(request.getType())
                .amount(request.getAmount())
                .description(request.getDescription())
                .transactionDate(request.getTransactionDate())
                .category(category)
                .user(user)
                .targetAccount(targetAccount)
                .receiptUrl(request.getReceiptUrl())
                .build();

        // Apply balance changes
        applyBalanceEffect(transaction);

        // Save
        transaction = transactionRepository.save(transaction);

        // Apply budget changes if EXPENSE
        if (transaction.getType() == TransactionType.EXPENSE && transaction.getCategory() != null) {
            updateBudgetSpent(transaction, transaction.getAmount());
        }

        return TransactionResponse.fromEntity(transaction);
    }

    @Transactional
    public TransactionResponse updateTransaction(Long id, TransactionRequest request, User user) {
        Transaction transaction = transactionRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("İşlem bulunamadı: " + id));

        if (!transaction.getUser().getId().equals(user.getId())) {
            throw new BadRequestException("Bu işlem üzerinde değişiklik yapma yetkiniz yok.");
        }

        // Revert old balance changes
        revertBalanceEffect(transaction);

        // Revert budget changes if it was EXPENSE
        if (transaction.getType() == TransactionType.EXPENSE && transaction.getCategory() != null) {
            updateBudgetSpent(transaction, -transaction.getAmount());
        }

        Account account = accountRepository.findByIdAndUser(request.getAccountId(), user)
                .orElseThrow(() -> new ResourceNotFoundException("Hesap bulunamadı: " + request.getAccountId()));

        Category category = null;
        if (request.getCategoryId() != null) {
            category = categoryRepository.findById(request.getCategoryId())
                    .orElseThrow(() -> new ResourceNotFoundException("Kategori bulunamadı: " + request.getCategoryId()));
        }

        Account targetAccount = null;
        if (request.getType() == TransactionType.TRANSFER) {
            if (request.getTargetAccountId() == null) {
                throw new BadRequestException("Transfer işlemi için alıcı hesap belirtilmelidir.");
            }
            targetAccount = accountRepository.findByIdAndUser(request.getTargetAccountId(), user)
                    .orElseThrow(() -> new ResourceNotFoundException("Alıcı hesap bulunamadı: " + request.getTargetAccountId()));
        }

        transaction.setAccount(account);
        transaction.setType(request.getType());
        transaction.setAmount(request.getAmount());
        transaction.setDescription(request.getDescription());
        transaction.setTransactionDate(request.getTransactionDate());
        transaction.setCategory(category);
        transaction.setTargetAccount(targetAccount);
        transaction.setReceiptUrl(request.getReceiptUrl());

        // Apply new balance changes
        applyBalanceEffect(transaction);

        // Save
        transaction = transactionRepository.save(transaction);

        // Apply budget changes if EXPENSE
        if (transaction.getType() == TransactionType.EXPENSE && transaction.getCategory() != null) {
            updateBudgetSpent(transaction, transaction.getAmount());
        }

        return TransactionResponse.fromEntity(transaction);
    }

    @Transactional
    public void deleteTransaction(Long id, User user) {
        Transaction transaction = transactionRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("İşlem bulunamadı: " + id));

        if (!transaction.getUser().getId().equals(user.getId())) {
            throw new BadRequestException("Bu işlemi silme yetkiniz yok.");
        }

        // Revert balance changes
        revertBalanceEffect(transaction);

        // Revert budget changes
        if (transaction.getType() == TransactionType.EXPENSE && transaction.getCategory() != null) {
            updateBudgetSpent(transaction, -transaction.getAmount());
        }

        transactionRepository.delete(transaction);
    }

    private void applyBalanceEffect(Transaction transaction) {
        Account account = transaction.getAccount();
        Double amount = transaction.getAmount();

        switch (transaction.getType()) {
            case INCOME -> {
                account.setBalance(account.getBalance() + amount);
                accountRepository.save(account);
            }
            case EXPENSE -> {
                account.setBalance(account.getBalance() - amount);
                accountRepository.save(account);
            }
            case TRANSFER -> {
                Account target = transaction.getTargetAccount();
                account.setBalance(account.getBalance() - amount);
                target.setBalance(target.getBalance() + amount);
                accountRepository.save(account);
                accountRepository.save(target);
            }
        }
    }

    private void revertBalanceEffect(Transaction transaction) {
        Account account = transaction.getAccount();
        Double amount = transaction.getAmount();

        switch (transaction.getType()) {
            case INCOME -> {
                account.setBalance(account.getBalance() - amount);
                accountRepository.save(account);
            }
            case EXPENSE -> {
                account.setBalance(account.getBalance() + amount);
                accountRepository.save(account);
            }
            case TRANSFER -> {
                Account target = transaction.getTargetAccount();
                account.setBalance(account.getBalance() + amount);
                target.setBalance(target.getBalance() - amount);
                accountRepository.save(account);
                accountRepository.save(target);
            }
        }
    }

    private void updateBudgetSpent(Transaction transaction, Double amountChange) {
        LocalDate date = transaction.getTransactionDate();
        String month = date.format(DateTimeFormatter.ofPattern("yyyy-MM"));

        budgetRepository.findByUserAndCategoryAndMonth(transaction.getUser(), transaction.getCategory(), month)
                .ifPresent(budget -> {
                    double oldSpent = budget.getSpentAmount();
                    double newSpent = oldSpent + amountChange;
                    budget.setSpentAmount(newSpent);
                    budgetRepository.save(budget);

                    // Check for budget overflow
                    if (newSpent > budget.getLimitAmount() && oldSpent <= budget.getLimitAmount()) {
                        String alertMsg = String.format(
                                "Dikkat! '%s' kategorisindeki harcamalarınız aylık bütçenizi (%s TL) aşmıştır. Güncel harcama: %s TL.",
                                budget.getCategory().getName(),
                                budget.getLimitAmount(),
                                newSpent
                        );
                        Notification warning = Notification.builder()
                                .user(transaction.getUser())
                                .type("BUDGET_WARNING")
                                .message(alertMsg)
                                .isRead(false)
                                .build();
                        notificationRepository.save(warning);
                    }
                });
    }
}
