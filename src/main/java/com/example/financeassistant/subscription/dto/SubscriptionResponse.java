package com.example.financeassistant.subscription.dto;

import com.example.financeassistant.subscription.entity.Subscription;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class SubscriptionResponse {
    private Long id;
    private String name;
    private Double amount;
    private String billingCycle;
    private LocalDate nextPaymentDate;

    public static SubscriptionResponse fromEntity(Subscription sub) {
        return SubscriptionResponse.builder()
                .id(sub.getId())
                .name(sub.getName())
                .amount(sub.getAmount())
                .billingCycle(sub.getBillingCycle())
                .nextPaymentDate(sub.getNextPaymentDate())
                .build();
    }
}
