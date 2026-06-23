package com.example.financeassistant.auth.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class TokenRefreshRequest {
    @NotBlank(message = "Refresh token boş bırakılamaz")
    private String refreshToken;
}
