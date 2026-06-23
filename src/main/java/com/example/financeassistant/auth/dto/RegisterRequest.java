package com.example.financeassistant.auth.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

@Data
public class RegisterRequest {

    @NotBlank(message = "Ad soyad boş bırakılamaz")
    private String fullName;

    @NotBlank(message = "E-posta boş bırakılamaz")
    @Email(message = "Geçersiz e-posta formatı")
    private String email;

    @NotBlank(message = "Şifre boş bırakılamaz")
    @Size(min = 6, message = "Şifre en az 6 karakter olmalıdır")
    private String password;

    private Double monthlyIncome;
    private String currency;
    private Double savingTargetPercentage;
}
