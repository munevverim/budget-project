package com.example.financeassistant.auth.service;

import com.example.financeassistant.auth.dto.*;
import com.example.financeassistant.auth.entity.RefreshToken;
import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.auth.repository.RefreshTokenRepository;
import com.example.financeassistant.auth.repository.UserRepository;
import com.example.financeassistant.common.exception.BadRequestException;
import com.example.financeassistant.common.exception.ResourceNotFoundException;
import com.example.financeassistant.common.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;

    @Value("${app.jwt.refresh-expiration-ms}")
    private long refreshTokenDurationMs;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Bu e-posta adresi zaten kullanımda.");
        }

        User user = User.builder()
                .fullName(request.getFullName())
                .email(request.getEmail())
                .password(passwordEncoder.encode(request.getPassword()))
                .monthlyIncome(request.getMonthlyIncome() != null ? request.getMonthlyIncome() : 0.0)
                .currency(request.getCurrency() != null ? request.getCurrency() : "TRY")
                .savingTargetPercentage(request.getSavingTargetPercentage() != null ? request.getSavingTargetPercentage() : 0.0)
                .build();

        user = userRepository.save(user);

        return loginUser(user);
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword())
        );

        User user = userRepository.findByEmail(request.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException("Kullanıcı bulunamadı."));

        return loginUser(user);
    }

    private AuthResponse loginUser(User user) {
        String accessToken = jwtService.generateToken(user);
        
        // Clean old token if exists
        refreshTokenRepository.deleteByUser(user);
        refreshTokenRepository.flush();
        
        RefreshToken refreshToken = createRefreshToken(user);

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken.getToken())
                .user(UserSummaryDto.builder()
                        .id(user.getId())
                        .fullName(user.getFullName())
                        .email(user.getEmail())
                        .build())
                .build();
    }

    public RefreshToken createRefreshToken(User user) {
        RefreshToken refreshToken = RefreshToken.builder()
                .user(user)
                .token(UUID.randomUUID().toString())
                .expiryDate(Instant.now().plusMillis(refreshTokenDurationMs))
                .build();
        return refreshTokenRepository.save(refreshToken);
    }

    public RefreshToken verifyExpiration(RefreshToken token) {
        if (token.getExpiryDate().isBefore(Instant.now())) {
            refreshTokenRepository.delete(token);
            throw new BadRequestException("Refresh token süresi dolmuş. Lütfen tekrar giriş yapın.");
        }
        return token;
    }

    @Transactional
    public AuthResponse refreshToken(TokenRefreshRequest request) {
        return refreshTokenRepository.findByToken(request.getRefreshToken())
                .map(this::verifyExpiration)
                .map(RefreshToken::getUser)
                .map(user -> {
                    String accessToken = jwtService.generateToken(user);
                    return AuthResponse.builder()
                            .accessToken(accessToken)
                            .refreshToken(request.getRefreshToken())
                            .user(UserSummaryDto.builder()
                                    .id(user.getId())
                                    .fullName(user.getFullName())
                                    .email(user.getEmail())
                                    .build())
                            .build();
                })
                .orElseThrow(() -> new ResourceNotFoundException("Geçersiz Refresh Token"));
    }

    @Transactional
    public void logout(String email) {
        User user = userRepository.findByEmail(email)
                .orElseThrow(() -> new ResourceNotFoundException("Kullanıcı bulunamadı."));
        refreshTokenRepository.deleteByUser(user);
    }
}
