package com.example.financeassistant.transaction.repository;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.transaction.entity.Transaction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface TransactionRepository extends JpaRepository<Transaction, Long>, JpaSpecificationExecutor<Transaction> {
    List<Transaction> findTop5ByUserOrderByTransactionDateDescCreatedAtDesc(User user);

    @org.springframework.data.jpa.repository.Query("SELECT COALESCE(SUM(t.amount), 0.0) FROM Transaction t " +
            "WHERE t.user = :user AND t.category = :category AND t.type = com.example.financeassistant.transaction.entity.TransactionType.EXPENSE " +
            "AND t.transactionDate >= :start AND t.transactionDate <= :end")
    Double sumExpensesByUserAndCategoryAndDateRange(
            @org.springframework.data.repository.query.Param("user") User user,
            @org.springframework.data.repository.query.Param("category") Category category,
            @org.springframework.data.repository.query.Param("start") LocalDate start,
            @org.springframework.data.repository.query.Param("end") LocalDate end
    );

    @org.springframework.data.jpa.repository.Query("SELECT COALESCE(SUM(t.amount), 0.0) FROM Transaction t " +
            "WHERE t.user = :user AND t.type = :type " +
            "AND t.transactionDate >= :start AND t.transactionDate <= :end")
    Double sumTransactionsByUserAndTypeAndDateRange(
            @org.springframework.data.repository.query.Param("user") User user,
            @org.springframework.data.repository.query.Param("type") com.example.financeassistant.transaction.entity.TransactionType type,
            @org.springframework.data.repository.query.Param("start") LocalDate start,
            @org.springframework.data.repository.query.Param("end") LocalDate end
    );

    @org.springframework.data.jpa.repository.Query("SELECT t.category.name, SUM(t.amount) FROM Transaction t " +
            "WHERE t.user = :user AND t.type = com.example.financeassistant.transaction.entity.TransactionType.EXPENSE " +
            "AND t.category IS NOT NULL " +
            "AND t.transactionDate >= :start AND t.transactionDate <= :end " +
            "GROUP BY t.category.name ORDER BY SUM(t.amount) DESC")
    List<Object[]> findTopCategoryByUserAndDateRange(
            @org.springframework.data.repository.query.Param("user") User user,
            @org.springframework.data.repository.query.Param("start") LocalDate start,
            @org.springframework.data.repository.query.Param("end") LocalDate end,
            org.springframework.data.domain.Pageable pageable
    );
}
