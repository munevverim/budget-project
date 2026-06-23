package com.example.financeassistant.category.service;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.dto.CategoryRequest;
import com.example.financeassistant.category.dto.CategoryResponse;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.category.repository.CategoryRepository;
import com.example.financeassistant.common.exception.BadRequestException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.event.ContextRefreshedEvent;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Slf4j
public class CategoryService {

    private final CategoryRepository categoryRepository;

    @EventListener(ContextRefreshedEvent.class)
    @Transactional
    public void seedDatabase() {
        if (categoryRepository.findByIsDefaultTrue().isEmpty()) {
            log.info("Varsayılan kategoriler veritabanına ekleniyor...");
            List<Category> defaultCategories = Arrays.asList(
                    Category.builder().name("Market").color("#FF9F43").icon("shopping_basket").isDefault(true).build(),
                    Category.builder().name("Kafe").color("#F53B57").icon("local_cafe").isDefault(true).build(),
                    Category.builder().name("Restoran").color("#FF5E36").icon("restaurant").isDefault(true).build(),
                    Category.builder().name("Ulaşım").color("#3E82FC").icon("directions_car").isDefault(true).build(),
                    Category.builder().name("Fatura").color("#10AC84").icon("receipt").isDefault(true).build(),
                    Category.builder().name("Kira").color("#5F27CD").icon("home").isDefault(true).build(),
                    Category.builder().name("Eğlence").color("#FF4D4D").icon("sports_esports").isDefault(true).build(),
                    Category.builder().name("Sağlık").color("#00D2D3").icon("medical_services").isDefault(true).build(),
                    Category.builder().name("Eğitim").color("#54A0FF").icon("school").isDefault(true).build(),
                    Category.builder().name("Maaş").color("#2ED573").icon("payments").isDefault(true).build(),
                    Category.builder().name("Ek gelir").color("#1DD1A1").icon("account_balance_wallet").isDefault(true).build()
            );
            categoryRepository.saveAll(defaultCategories);
            log.info("Varsayılan kategoriler başarıyla yüklendi.");
        }
    }

    public List<CategoryResponse> getCategoriesForUser(User user) {
        return categoryRepository.findByUserOrIsDefaultTrue(user).stream()
                .map(CategoryResponse::fromEntity)
                .collect(Collectors.toList());
    }

    public List<CategoryResponse> getDefaultCategories() {
        return categoryRepository.findByIsDefaultTrue().stream()
                .map(CategoryResponse::fromEntity)
                .collect(Collectors.toList());
    }

    @Transactional
    public CategoryResponse createCustomCategory(CategoryRequest request, User user) {
        String trimmedName = request.getName().trim();

        if (categoryRepository.existsByNameIgnoreCaseAndIsDefaultTrue(trimmedName) || 
            categoryRepository.existsByNameIgnoreCaseAndUser(trimmedName, user)) {
            throw new BadRequestException("Bu isimde bir kategori zaten mevcut.");
        }

        Category category = Category.builder()
                .name(trimmedName)
                .color(request.getColor() != null ? request.getColor() : "#7F8C8D")
                .icon(request.getIcon() != null ? request.getIcon() : "label")
                .isDefault(false)
                .user(user)
                .build();

        category = categoryRepository.save(category);
        return CategoryResponse.fromEntity(category);
    }
}
