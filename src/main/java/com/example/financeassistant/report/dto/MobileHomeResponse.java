package com.example.financeassistant.report.dto;

import com.example.financeassistant.notification.dto.NotificationResponse;
import com.example.financeassistant.subscription.dto.SubscriptionResponse;
import com.example.financeassistant.transaction.dto.TransactionResponse;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MobileHomeResponse {
    private Double monthlyIncome;
    private Double monthlyExpense;
    private Double remaining;
    private String topCategory;
    private Double savingRate;
    private List<TransactionResponse> recentTransactions;
    private List<NotificationResponse> budgetWarnings;
    private List<String> aiSuggestions;
    private List<SubscriptionResponse> upcomingSubscriptions;
}
