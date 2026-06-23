package com.example.financeassistant.category.controller;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.dto.CategoryRequest;
import com.example.financeassistant.category.dto.CategoryResponse;
import com.example.financeassistant.category.service.CategoryService;
import com.example.financeassistant.common.response.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/categories")
@RequiredArgsConstructor
public class CategoryController {

    private final CategoryService categoryService;

    @GetMapping
    public ResponseEntity<ApiResponse<List<CategoryResponse>>> getCategories(@AuthenticationPrincipal User user) {
        List<CategoryResponse> categories = categoryService.getCategoriesForUser(user);
        return ResponseEntity.ok(ApiResponse.success("Kategoriler başarıyla listelendi.", categories));
    }

    @GetMapping("/default")
    public ResponseEntity<ApiResponse<List<CategoryResponse>>> getDefaultCategories() {
        List<CategoryResponse> categories = categoryService.getDefaultCategories();
        return ResponseEntity.ok(ApiResponse.success("Varsayılan kategoriler listelendi.", categories));
    }

    @PostMapping
    public ResponseEntity<ApiResponse<CategoryResponse>> createCustomCategory(
            @Valid @RequestBody CategoryRequest request,
            @AuthenticationPrincipal User user
    ) {
        CategoryResponse category = categoryService.createCustomCategory(request, user);
        return ResponseEntity.ok(ApiResponse.success("Özel kategori başarıyla oluşturuldu.", category));
    }
}
