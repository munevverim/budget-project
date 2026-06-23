package com.example.financeassistant.account.controller;

import com.example.financeassistant.account.dto.AccountRequest;
import com.example.financeassistant.account.dto.AccountResponse;
import com.example.financeassistant.account.service.AccountService;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.response.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/accounts")
@RequiredArgsConstructor
public class AccountController {

    private final AccountService accountService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<AccountResponse>>> getAllAccounts(@AuthenticationPrincipal User user) {
        List<AccountResponse> accounts = accountService.getAllAccounts(user);
        return ResponseEntity.ok(ApiResponse.success("Hesaplar başarıyla listelendi.", accounts));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<AccountResponse>> createAccount(
            @Valid @RequestBody AccountRequest request,
            @AuthenticationPrincipal User user
    ) {
        AccountResponse account = accountService.createAccount(request, user);
        return ResponseEntity.ok(ApiResponse.success("Hesap başarıyla oluşturuldu.", account));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<AccountResponse>> updateAccount(
            @PathVariable Long id,
            @Valid @RequestBody AccountRequest request,
            @AuthenticationPrincipal User user
    ) {
        AccountResponse account = accountService.updateAccount(id, request, user);
        return ResponseEntity.ok(ApiResponse.success("Hesap başarıyla güncellendi.", account));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteAccount(
            @PathVariable Long id,
            @AuthenticationPrincipal User user
    ) {
        accountService.deleteAccount(id, user);
        return ResponseEntity.ok(ApiResponse.success("Hesap başarıyla silindi."));
    }
}
