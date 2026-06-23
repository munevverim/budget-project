package com.example.financeassistant.subscription.controller;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.response.ApiResponse;
import com.example.financeassistant.subscription.dto.SubscriptionRequest;
import com.example.financeassistant.subscription.dto.SubscriptionResponse;
import com.example.financeassistant.subscription.service.SubscriptionService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/subscriptions")
@RequiredArgsConstructor
public class SubscriptionController {

    private final SubscriptionService subscriptionService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<SubscriptionResponse>>> getAllSubscriptions(@AuthenticationPrincipal User user) {
        List<SubscriptionResponse> subscriptions = subscriptionService.getAllSubscriptions(user);
        return ResponseEntity.ok(ApiResponse.success("Abonelikler başarıyla listelendi.", subscriptions));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<SubscriptionResponse>> createSubscription(
            @Valid @RequestBody SubscriptionRequest request,
            @AuthenticationPrincipal User user
    ) {
        SubscriptionResponse subscription = subscriptionService.createSubscription(request, user);
        return ResponseEntity.ok(ApiResponse.success("Abonelik başarıyla oluşturuldu.", subscription));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Void>> deleteSubscription(
            @PathVariable Long id,
            @AuthenticationPrincipal User user
    ) {
        subscriptionService.deleteSubscription(id, user);
        return ResponseEntity.ok(ApiResponse.success("Abonelik başarıyla silindi."));
    }
}
