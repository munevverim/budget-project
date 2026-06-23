package com.example.financeassistant.report.controller;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.common.response.ApiResponse;
import com.example.financeassistant.report.dto.MobileHomeResponse;
import com.example.financeassistant.report.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/mobile")
@RequiredArgsConstructor
public class MobileHomeController {

    private final ReportService reportService;

    @GetMapping("/home")
    public ResponseEntity<ApiResponse<MobileHomeResponse>> getMobileHomeData(@AuthenticationPrincipal User user) {
        MobileHomeResponse homeData = reportService.getMobileHomeData(user);
        return ResponseEntity.ok(ApiResponse.success("Mobil ana ekran verileri yüklendi.", homeData));
    }
}
