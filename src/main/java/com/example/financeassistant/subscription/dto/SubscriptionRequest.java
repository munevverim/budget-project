package com.example.financeassistant.subscription.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import lombok.Data;

import java.time.LocalDate;

@Data
public class SubscriptionRequest {

    @NotBlank(message = "Abonelik adı boş bırakılamaz")
    private String name;

    @NotNull(message = "Tutar belirtilmelidir")
    @Positive(message = "Tutar sıfırdan büyük olmalıdır")
    private Double amount;

    private String billingCycle; // MONTHLY, YEARLY

    @NotNull(message = "Sonraki ödeme tarihi belirtilmelidir")
    private LocalDate nextPaymentDate;
}
