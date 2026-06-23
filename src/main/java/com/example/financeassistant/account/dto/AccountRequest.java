package com.example.financeassistant.account.dto;

import com.example.financeassistant.account.entity.AccountType;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AccountRequest {

    @NotBlank(message = "Hesap adı boş bırakılamaz")
    private String name;

    @NotNull(message = "Hesap türü seçilmelidir")
    private AccountType type;

    @NotNull(message = "Başlangıç bakiyesi belirtilmelidir")
    private Double balance;

    @NotBlank(message = "Para birimi belirtilmelidir")
    private String currency;
}
