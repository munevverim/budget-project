package com.example.financeassistant.ai.service;

import com.example.financeassistant.auth.entity.User;
import com.example.financeassistant.category.entity.Category;
import com.example.financeassistant.category.repository.CategoryRepository;
import com.example.financeassistant.transaction.entity.TransactionType;
import com.example.financeassistant.transaction.repository.TransactionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.YearMonth;
import java.util.*;

@Service
@RequiredArgsConstructor
public class AiService {

    private final CategoryRepository categoryRepository;
    private final TransactionRepository transactionRepository;

    public Optional<Category> predictCategory(String description) {
        if (description == null || description.isBlank()) {
            return Optional.empty();
        }

        String descLower = description.toLowerCase(Locale.forLanguageTag("tr-TR"));

        // Match keywords to default category names
        String categoryName = null;

        if (containsAny(descLower, "starbucks", "kahve", "cafe", "espresso", "nero", "kahvesi", "tea", "çay")) {
            categoryName = "Kafe";
        } else if (containsAny(descLower, "burger", "mcdonald", "yemek", "döner", "restoran", "kebap", "pizza", "lahmacun", "lokanta")) {
            categoryName = "Restoran";
        } else if (containsAny(descLower, "a101", "şok", "migros", "carrefour", "bim", "bakkal", "market", "süpermarket", "manav", "kasap")) {
            categoryName = "Market";
        } else if (containsAny(descLower, "shell", "opet", "petrol", "benzin", "yakıt", "otobüs", "metro", "taksi", "uber", "bilet", "akbil", "kart38", "eges")) {
            categoryName = "Ulaşım";
        } else if (containsAny(descLower, "netflix", "spotify", "premium", "playstation", "youtube", "game pass", "steam", "sinema", "konser", "eğlence")) {
            categoryName = "Eğlence";
        } else if (containsAny(descLower, "fatura", "elektrik", "su", "doğalgaz", "telekom", "turkcell", "vodafone", "internet", "abonelik")) {
            categoryName = "Fatura";
        } else if (containsAny(descLower, "kira", "ev sahibi", "rent", "konut")) {
            categoryName = "Kira";
        } else if (containsAny(descLower, "eczane", "doktor", "hastane", "ilaç", "medikal", "klinik", "diş")) {
            categoryName = "Sağlık";
        } else if (containsAny(descLower, "okul", "kitap", "kurs", "üniversite", "kırtasiye", "eğitim", "ders")) {
            categoryName = "Eğitim";
        } else if (containsAny(descLower, "maaş", "payroll", "salary", "hakediş")) {
            categoryName = "Maaş";
        } else if (containsAny(descLower, "faiz", "ek gelir", "yatırım", "temettü", "bonus", "hediye")) {
            categoryName = "Ek gelir";
        }

        if (categoryName != null) {
            return categoryRepository.findByNameIgnoreCaseAndIsDefaultTrue(categoryName);
        }

        return Optional.empty();
    }

    private boolean containsAny(String source, String... keywords) {
        return Arrays.stream(keywords).anyMatch(source::contains);
    }

    public Map<String, Object> generateInsights(User user) {
        LocalDate now = LocalDate.now();
        YearMonth thisMonthVal = YearMonth.from(now);
        YearMonth lastMonthVal = thisMonthVal.minusMonths(1);

        LocalDate startThis = thisMonthVal.atDay(1);
        LocalDate endThis = thisMonthVal.atEndOfMonth();

        LocalDate startLast = lastMonthVal.atDay(1);
        LocalDate endLast = lastMonthVal.atEndOfMonth();

        Double thisMonthExpense = transactionRepository.sumTransactionsByUserAndTypeAndDateRange(
                user, TransactionType.EXPENSE, startThis, endThis
        );
        Double lastMonthExpense = transactionRepository.sumTransactionsByUserAndTypeAndDateRange(
                user, TransactionType.EXPENSE, startLast, endLast
        );

        String summary;
        String riskLevel = "LOW";
        List<String> suggestions = new ArrayList<>();

        if (lastMonthExpense > 0) {
            double ratio = (thisMonthExpense - lastMonthExpense) / lastMonthExpense * 100.0;
            ratio = Math.round(ratio * 100.0) / 100.0;

            if (ratio > 20.0) {
                summary = String.format("Bu ay harcamalarınız geçen aya göre %% %s arttı. Lütfen harcamalarınızı kontrol edin.", ratio);
                riskLevel = "HIGH";
                suggestions.add("Kategori bazlı bütçe limitleri koyarak harcamalarınızı sınırlayabilirsiniz.");
            } else if (ratio > 0.0) {
                summary = String.format("Bu ay harcamalarınız geçen aya göre %% %s oranında hafif artış gösterdi.", ratio);
                riskLevel = "MEDIUM";
                suggestions.add("Bu ayın kalanında lüks harcamalarınızı (örneğin restoran ve eğlence) azaltmayı düşünebilirsiniz.");
            } else {
                summary = String.format("Tebrikler! Bu ay geçen aya göre %% %s daha az harcama yaptınız.", Math.abs(ratio));
                riskLevel = "LOW";
                suggestions.add("Tasarruflarınızı Ziraat Bankası veya Papara üzerinden yatırım hesabına aktarabilirsiniz.");
            }
        } else {
            summary = "Bu ay harcamalarınız izlenmeye başlandı. Henüz kıyaslama yapacak geçmiş veri bulunmuyor.";
            suggestions.add("Harcamalarınızı kaydetmeye devam edin, yapay zeka analiziniz önümüzdeki ay hazır olacaktır.");
        }

        // Add contextual suggestions based on category balances
        Optional<Category> cafeOpt = categoryRepository.findByNameIgnoreCaseAndIsDefaultTrue("Kafe");
        if (cafeOpt.isPresent()) {
            Double cafeThis = transactionRepository.sumExpensesByUserAndCategoryAndDateRange(user, cafeOpt.get(), startThis, endThis);
            Double cafeLast = transactionRepository.sumExpensesByUserAndCategoryAndDateRange(user, cafeOpt.get(), startLast, endLast);
            
            if (cafeThis > 0 && cafeLast > 0 && (cafeThis - cafeLast) / cafeLast > 0.25) {
                suggestions.add("Kafe harcamaların geçen aya göre ciddi oranda arttı. Haftalık kahve harcamanı takip etmen tasarruf sağlayabilir.");
                suggestions.add("Kafe bütçeni 2000 TL ile sınırlandırmanı öneririz.");
            }
        }

        if (suggestions.isEmpty()) {
            suggestions.add("Genel bütçe dengenizi korumak için harcamalarınızı günlük takip edin.");
        }

        Map<String, Object> insightMap = new HashMap<>();
        insightMap.put("summary", summary);
        insightMap.put("riskLevel", riskLevel);
        insightMap.put("suggestions", suggestions);

        return insightMap;
    }
}
