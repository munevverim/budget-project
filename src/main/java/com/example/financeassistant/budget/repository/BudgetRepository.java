package com.example.financeassistant.budget.repository;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.budget.entity.Budget;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface BudgetRepository extends JpaRepository<Budget, Long> {
    Optional<Budget> findByUserAndCategoryAndMonth(User user, Category category, String month);
    List<Budget> findByUserAndMonth(User user, String month);
}
