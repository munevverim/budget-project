package com.example.financeassistant.account.service;

import com.example.financeassistant.account.dto.AccountRequest;
import com.example.financeassistant.account.dto.AccountResponse;
import com.example.financeassistant.account.entity.Account;
import com.example.financeassistant.account.repository.AccountRepository;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.exception.ResourceNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class AccountService {

    private final AccountRepository accountRepository;

    public List<AccountResponse> getAllAccounts(User user) {
        return accountRepository.findByUser(user).stream()
                .map(AccountResponse::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional
    public AccountResponse createAccount(AccountRequest request, User user) {
        Account account = Account.builder()
                .name(request.getName())
                .type(request.getType())
                .balance(request.getBalance())
                .currency(request.getCurrency())
                .user(user)
                .build();
        account = accountRepository.save(account);
        return AccountResponse.fromEntity(account);
    }

    @Transactional
    public AccountResponse updateAccount(Long id, AccountRequest request, User user) {
        Account account = accountRepository.findByIdAndUser(id, user)
                .orElseThrow(() -> new ResourceNotFoundException("Hesap bulunamadı: " + id));

        account.setName(request.getName());
        account.setType(request.getType());
        account.setBalance(request.getBalance());
        account.setCurrency(request.getCurrency());

        account = accountRepository.save(account);
        return AccountResponse.fromEntity(account);
    }

    @Transactional
    public void deleteAccount(Long id, User user) {
        Account account = accountRepository.findByIdAndUser(id, user)
                .orElseThrow(() -> new ResourceNotFoundException("Hesap bulunamadı: " + id));
        accountRepository.delete(account);
    }
}
