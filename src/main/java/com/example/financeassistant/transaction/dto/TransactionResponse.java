package com.example.financeassistant.transaction.dto;

import com.example.financeassistant.transaction.entity.Transaction;
import com.example.financeassistant.transaction.entity.TransactionType;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TransactionResponse {
    private Long id;
    private Long accountId;
    private String accountName;
    private TransactionType type;
    private Double amount;
    private String description;
    private LocalDate transactionDate;
    private Long categoryId;
    private String categoryName;
    private String categoryColor;
    private String categoryIcon;
    private Long targetAccountId;
    private String targetAccountName;
    private String receiptUrl;

    public static TransactionResponse fromEntity(Transaction transaction) {
        return TransactionResponse.builder()
                .id(transaction.getId())
                .accountId(transaction.getAccount().getId())
                .accountName(transaction.getAccount().getName())
                .type(transaction.getType())
                .amount(transaction.getAmount())
                .description(transaction.getDescription())
                .transactionDate(transaction.getTransactionDate())
                .categoryId(transaction.getCategory() != null ? transaction.getCategory().getId() : null)
                .categoryName(transaction.getCategory() != null ? transaction.getCategory().getName() : null)
                .categoryColor(transaction.getCategory() != null ? transaction.getCategory().getColor() : null)
                .categoryIcon(transaction.getCategory() != null ? transaction.getCategory().getIcon() : null)
                .targetAccountId(transaction.getTargetAccount() != null ? transaction.getTargetAccount().getId() : null)
                .targetAccountName(transaction.getTargetAccount() != null ? transaction.getTargetAccount().getName() : null)
                .receiptUrl(transaction.getReceiptUrl())
                .build();
    }
}
