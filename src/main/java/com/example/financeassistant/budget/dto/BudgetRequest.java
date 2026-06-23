package com.example.financeassistant.budget.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import lombok.Data;

@Data
public class BudgetRequest {

    @NotNull(message = "Kategori seçilmelidir")
    private Long categoryId;

    @NotNull(message = "Limit tutarı belirtilmelidir")
    @Positive(message = "Limit tutarı sıfırdan büyük olmalıdır")
    private Double limitAmount;

    @NotBlank(message = "Bütçe ayı belirtilmelidir")
    @Pattern(regexp = "^\\d{4}-\\d{2}$", message = "Bütçe ayı YYYY-MM formatında olmalıdır (örn: 2026-06)")
    private String month;
}
