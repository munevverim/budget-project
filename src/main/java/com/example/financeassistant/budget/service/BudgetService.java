package com.example.financeassistant.budget.service;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.category.repository.CategoryRepository;
import com.example.financeassistant.common.exception.ResourceNotFoundException;
import com.example.financeassistant.budget.dto.BudgetRequest;
import com.example.financeassistant.budget.dto.BudgetResponse;
import com.example.financeassistant.budget.entity.Budget;
import com.example.financeassistant.budget.repository.BudgetRepository;
import com.example.financeassistant.transaction.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class BudgetService {

    private final BudgetRepository budgetRepository;
    private final CategoryRepository categoryRepository;
    private final TransactionRepository transactionRepository;

    public List<BudgetResponse> getBudgetsForMonth(User user, String month) {
        return budgetRepository.findByUserAndMonth(user, month).stream()
                .map(BudgetResponse::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional
    public BudgetResponse createOrUpdateBudget(BudgetRequest request, User user) {
        Category category = categoryRepository.findById(request.getCategoryId())
                .orElseThrow(() -> new ResourceNotFoundException("Kategori bulunamadı: " + request.getCategoryId()));

        // Parse month and calculate currently spent amount in that month
        YearMonth yearMonth = YearMonth.parse(request.getMonth());
        LocalDate start = yearMonth.atDay(1);
        LocalDate end = yearMonth.atEndOfMonth();

        Double currentSpent = transactionRepository.sumExpensesByUserAndCategoryAndDateRange(user, category, start, end);

        Optional<Budget> existingBudgetOpt = budgetRepository.findByUserAndCategoryAndMonth(user, category, request.getMonth());
        Budget budget;

        if (existingBudgetOpt.isPresent()) {
            budget = existingBudgetOpt.get();
            budget.setLimitAmount(request.getLimitAmount());
            budget.setSpentAmount(currentSpent);
        } else {
            budget = Budget.builder()
                    .user(user)
                    .category(category)
                    .month(request.getMonth())
                    .limitAmount(request.getLimitAmount())
                    .spentAmount(currentSpent)
                    .build();
        }

        budget = budgetRepository.save(budget);
        return BudgetResponse.fromEntity(budget);
    }
}
