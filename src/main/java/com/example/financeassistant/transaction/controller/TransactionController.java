package com.example.financeassistant.transaction.controller;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.response.ApiResponse;
import com.example.financeassistant.common.response.PaginationResponse;
import com.example.financeassistant.transaction.dto.TransactionRequest;
import com.example.financeassistant.transaction.dto.TransactionResponse;
import com.example.financeassistant.transaction.entity.TransactionType;
import com.example.financeassistant.transaction.service.TransactionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/transactions")
@RequiredArgsConstructor
public class TransactionController {

    private final TransactionService transactionService;

    @GetMapping
    public ResponseEntity<ApiResponse<PaginationResponse<TransactionResponse>>> getTransactions(
            @AuthenticationPrincipal User user,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate endDate,
            @RequestParam(required = false) TransactionType type,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) Long accountId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size,
            @RequestParam(defaultValue = "transactionDate") String sortBy,
            @RequestParam(defaultValue = "DESC") String direction
    ) {
        Sort sort = Sort.by(Sort.Direction.fromString(direction), sortBy)
                .and(Sort.by(Sort.Direction.DESC, "createdAt"));
        Pageable pageable = PageRequest.of(page, size, sort);

        Page<TransactionResponse> pageResult = transactionService.getTransactions(
                user, startDate, endDate, type, categoryId, accountId, pageable
        );

        PaginationResponse<TransactionResponse> response = PaginationResponse.fromPage(pageResult);
        return ResponseEntity.ok(ApiResponse.success("İşlemler başarıyla listelendi.", response));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<TransactionResponse>> createTransaction(
            @Valid @RequestBody TransactionRequest request,
            @AuthenticationPrincipal User user
    ) {
        TransactionResponse transaction = transactionService.createTransaction(request, user);
        return ResponseEntity.ok(ApiResponse.success("İşlem başarıyla kaydedildi.", transaction));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<TransactionResponse>> updateTransaction(
            @PathVariable Long id,
            @Valid @RequestBody TransactionRequest request,
            @AuthenticationPrincipal User user
    ) {
        TransactionResponse transaction = transactionService.updateTransaction(id, request, user);
        return ResponseEntity.ok(ApiResponse.success("İşlem başarıyla güncellendi.", transaction));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteTransaction(
            @PathVariable Long id,
            @AuthenticationPrincipal User user
    ) {
        transactionService.deleteTransaction(id, user);
        return ResponseEntity.ok(ApiResponse.success("İşlem başarıyla silindi."));
    }
}
