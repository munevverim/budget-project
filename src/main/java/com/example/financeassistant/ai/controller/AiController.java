package com.example.financeassistant.ai.controller;

import com.example.financeassistant.ai.service.AiService;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.dto.CategoryResponse;
import com.example.financeassistant.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/ai")
@RequiredArgsConstructor
public class AiController {

    private final AiService aiService;

    @GetMapping("/predict-category")
    public ResponseEntity<ApiResponse<CategoryResponse>> predictCategory(@RequestParam String description) {
        return aiService.predictCategory(description)
                .map(category -> ResponseEntity.ok(ApiResponse.success(
                        "Kategori tahmin edildi.", 
                        CategoryResponse.fromEntity(category)
                )))
                .orElseGet(() -> ResponseEntity.ok(ApiResponse.success("Açıklamaya uygun kategori bulunamadı.", null)));
    }

    @GetMapping("/insights")
    public ResponseEntity<ApiResponse<Map<String, Object>>> getInsights(@AuthenticationPrincipal User user) {
        Map<String, Object> insights = aiService.generateInsights(user);
        return ResponseEntity.ok(ApiResponse.success("Yapay zeka önerileri üretildi.", insights));
    }
}
