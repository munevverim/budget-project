package com.example.financeassistant.subscription.repository;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.subscription.entity.Subscription;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface SubscriptionRepository extends JpaRepository<Subscription, Long> {
    List<Subscription> findByUser(User user);
    List<Subscription> findByUserOrderByNextPaymentDateAsc(User user);
}
