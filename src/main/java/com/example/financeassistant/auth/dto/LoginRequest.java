package com.example.financeassistant.auth.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class LoginRequest {

    @NotBlank(message = "E-posta boş bırakılamaz")
    @Email(message = "Geçersiz e-posta formatı")
    private String email;

    @NotBlank(message = "Şifre boş bırakılamaz")
    private String password;
}
