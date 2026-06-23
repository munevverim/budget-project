package com.example.financeassistant.subscription.service;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.exception.ResourceNotFoundException;
import com.example.financeassistant.subscription.dto.SubscriptionRequest;
import com.example.financeassistant.subscription.dto.SubscriptionResponse;
import com.example.financeassistant.subscription.entity.Subscription;
import com.example.financeassistant.subscription.repository.SubscriptionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SubscriptionService {

    private final SubscriptionRepository subscriptionRepository;

    public List<SubscriptionResponse> getAllSubscriptions(User user) {
        return subscriptionRepository.findByUserOrderByNextPaymentDateAsc(user).stream()
                .map(SubscriptionResponse::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional
    public SubscriptionResponse createSubscription(SubscriptionRequest request, User user) {
        Subscription subscription = Subscription.builder()
                .name(request.getName())
                .amount(request.getAmount())
                .billingCycle(request.getBillingCycle() != null ? request.getBillingCycle() : "MONTHLY")
                .nextPaymentDate(request.getNextPaymentDate())
                .user(user)
                .build();

        subscription = subscriptionRepository.save(subscription);
        return SubscriptionResponse.fromEntity(subscription);
    }

    @Transactional
    public void deleteSubscription(Long id, User user) {
        Subscription subscription = subscriptionRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Abonelik bulunamadı: " + id));

        if (!subscription.getUser().getId().equals(user.getId())) {
            throw new ResourceNotFoundException("Abonelik bulunamadı: " + id);
        }

        subscriptionRepository.delete(subscription);
    }
}
