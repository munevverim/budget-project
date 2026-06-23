package com.example.financeassistant.budget.dto;

import com.example.financeassistant.budget.entity.Budget;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BudgetResponse {
    private Long id;
    private Long categoryId;
    private String categoryName;
    private String categoryColor;
    private String categoryIcon;
    private Double limitAmount;
    private Double spentAmount;
    private Double remainingAmount;
    private Double usagePercent;
    private String month;

    public static BudgetResponse fromEntity(Budget budget) {
        double limit = budget.getLimitAmount();
        double spent = budget.getSpentAmount();
        double remaining = limit - spent;
        double percent = limit > 0 ? (spent / limit) * 100.0 : 0.0;
        
        // Round to 2 decimal places
        percent = Math.round(percent * 100.0) / 100.0;
        remaining = Math.round(remaining * 100.0) / 100.0;

        return BudgetResponse.builder()
                .id(budget.getId())
                .categoryId(budget.getCategory().getId())
                .categoryName(budget.getCategory().getName())
                .categoryColor(budget.getCategory().getColor())
                .categoryIcon(budget.getCategory().getIcon())
                .limitAmount(limit)
                .spentAmount(spent)
                .remainingAmount(remaining)
                .usagePercent(percent)
                .month(budget.getMonth())
                .build();
    }
}
