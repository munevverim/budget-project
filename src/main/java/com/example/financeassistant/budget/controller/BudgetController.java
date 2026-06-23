package com.example.financeassistant.budget.controller;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.response.ApiResponse;
import com.example.financeassistant.budget.dto.BudgetRequest;
import com.example.financeassistant.budget.dto.BudgetResponse;
import com.example.financeassistant.budget.service.BudgetService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

@RestController
@RequestMapping("/api/budgets")
@RequiredArgsConstructor
public class BudgetController {

    private final BudgetService budgetService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<BudgetResponse>>> getBudgets(
            @AuthenticationPrincipal User user,
            @RequestParam(required = false) String month
    ) {
        if (month == null) {
            month = LocalDate.now().format(DateTimeFormatter.ofPattern("yyyy-MM"));
        }
        List<BudgetResponse> budgets = budgetService.getBudgetsForMonth(user, month);
        return ResponseEntity.ok(ApiResponse.success("Bütçeler başarıyla listelendi.", budgets));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<BudgetResponse>> createOrUpdateBudget(
            @Valid @RequestBody BudgetRequest request,
            @AuthenticationPrincipal User user
    ) {
        BudgetResponse budget = budgetService.createOrUpdateBudget(request, user);
        return ResponseEntity.ok(ApiResponse.success("Bütçe başarıyla güncellendi.", budget));
    }
}
