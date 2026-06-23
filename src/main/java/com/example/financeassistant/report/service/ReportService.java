package com.example.financeassistant.report.service;

import com.example.financeassistant.ai.service.AiService;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.notification.dto.NotificationResponse;
import com.example.financeassistant.notification.repository.NotificationRepository;
import com.example.financeassistant.report.dto.MobileHomeResponse;
import com.example.financeassistant.subscription.dto.SubscriptionResponse;
import com.example.financeassistant.subscription.repository.SubscriptionRepository;
import com.example.financeassistant.transaction.dto.TransactionResponse;
import com.example.financeassistant.transaction.entity.TransactionType;
import com.example.financeassistant.transaction.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class ReportService {

    private final TransactionRepository transactionRepository;
    private final NotificationRepository notificationRepository;
    private final SubscriptionRepository subscriptionRepository;
    private final AiService aiService;

    @SuppressWarnings("unchecked")
    public MobileHomeResponse getMobileHomeData(User user) {
        LocalDate now = LocalDate.now();
        YearMonth thisMonth = YearMonth.from(now);
        LocalDate start = thisMonth.atDay(1);
        LocalDate end = thisMonth.atEndOfMonth();

        // 1. Calculate monthly income and expense
        Double monthlyIncome = transactionRepository.sumTransactionsByUserAndTypeAndDateRange(
                user, TransactionType.INCOME, start, end
        );
        Double monthlyExpense = transactionRepository.sumTransactionsByUserAndTypeAndDateRange(
                user, TransactionType.EXPENSE, start, end
        );

        double remaining = monthlyIncome - monthlyExpense;
        double savingRate = monthlyIncome > 0 ? (remaining / monthlyIncome) * 100.0 : 0.0;
        
        // Round decimal values
        remaining = Math.round(remaining * 100.0) / 100.0;
        savingRate = Math.round(savingRate * 100.0) / 100.0;

        // 2. Find top category
        String topCategory = "Yok";
        List<Object[]> topCatResult = transactionRepository.findTopCategoryByUserAndDateRange(
                user, start, end, PageRequest.of(0, 1)
        );
        if (topCatResult != null && !topCatResult.isEmpty()) {
            topCategory = (String) topCatResult.get(0)[0];
        }

        // 3. Get last 5 transactions
        List<TransactionResponse> recentTransactions = transactionRepository
                .findTop5ByUserOrderByTransactionDateDescCreatedAtDesc(user)
                .stream()
                .map(TransactionResponse::fromEntity)
                .collect(Collectors.toList());

        // 4. Get active budget notifications
        List<NotificationResponse> budgetWarnings = notificationRepository
                .findByUserAndIsReadFalse(user)
                .stream()
                .map(NotificationResponse::fromEntity)
                .collect(Collectors.toList());

        // 5. Generate AI insights & suggestions
        Map<String, Object> aiData = aiService.generateInsights(user);
        List<String> suggestions = (List<String>) aiData.get("suggestions");
        String summary = (String) aiData.get("summary");
        
        // Insert general summary into suggestions as the first item
        List<String> combinedSuggestions = new java.util.ArrayList<>();
        combinedSuggestions.add(summary);
        combinedSuggestions.addAll(suggestions);

        // 6. Get upcoming subscriptions
        List<SubscriptionResponse> upcomingSubscriptions = subscriptionRepository
                .findByUserOrderByNextPaymentDateAsc(user)
                .stream()
                .map(SubscriptionResponse::fromEntity)
                .collect(Collectors.toList());

        return MobileHomeResponse.builder()
                .monthlyIncome(monthlyIncome)
                .monthlyExpense(monthlyExpense)
                .remaining(remaining)
                .topCategory(topCategory)
                .savingRate(savingRate)
                .recentTransactions(recentTransactions)
                .budgetWarnings(budgetWarnings)
                .aiSuggestions(combinedSuggestions)
                .upcomingSubscriptions(upcomingSubscriptions)
                .build();
    }
}
