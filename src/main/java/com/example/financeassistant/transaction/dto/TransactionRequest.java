package com.example.financeassistant.transaction.dto;

import com.example.financeassistant.transaction.entity.TransactionType;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;

import java.time.LocalDate;

@Data
public class TransactionRequest {

    @NotNull(message = "Hesap seçilmelidir")
    private Long accountId;

    @NotNull(message = "İşlem türü seçilmelidir")
    private TransactionType type;

    @NotNull(message = "Tutar girilmelidir")
    @Positive(message = "Tutar sıfırdan büyük olmalıdır")
    private Double amount;

    private String description;

    @NotNull(message = "İşlem tarihi belirtilmelidir")
    private LocalDate transactionDate;

    private Long categoryId;

    private Long targetAccountId;

    private String receiptUrl;
}
