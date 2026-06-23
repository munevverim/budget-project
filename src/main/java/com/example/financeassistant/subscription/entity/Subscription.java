package com.example.financeassistant.subscription.entity;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDate;

@Entity
@Table(name = "subscriptions")
@Getter
@Setter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class Subscription extends BaseEntity {

    @Column(nullable = false)
    private String name;

    @Column(nullable = false)
    private Double amount;

    @Column(name = "billing_cycle", nullable = false)
    @Builder.Default
    private String billingCycle = "MONTHLY"; // MONTHLY, YEARLY

    @Column(name = "next_payment_date", nullable = false)
    private LocalDate nextPaymentDate;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;
}
