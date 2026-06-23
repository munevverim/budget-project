package com.example.financeassistant.category.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class CategoryRequest {
    @NotBlank(message = "Kategori ismi boş bırakılamaz")
    private String name;
    private String color;
    private String icon;
}
