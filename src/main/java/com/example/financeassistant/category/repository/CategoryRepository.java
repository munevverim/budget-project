package com.example.financeassistant.category.repository;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CategoryRepository extends JpaRepository<Category, Long> {
    List<Category> findByIsDefaultTrue();
    List<Category> findByUserOrIsDefaultTrue(User user);
    Optional<Category> findByNameIgnoreCaseAndIsDefaultTrue(String name);
    Optional<Category> findByNameIgnoreCaseAndUser(String name, User user);
    boolean existsByNameIgnoreCaseAndUser(String name, User user);
    boolean existsByNameIgnoreCaseAndIsDefaultTrue(String name);
}
