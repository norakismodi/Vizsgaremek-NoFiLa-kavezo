package com.vizsgaremek.backend.service;

import com.vizsgaremek.backend.exception.BadRequestException;
import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Locale;
import java.util.Map;

public final class CouponService {
    private CouponService() {}
    private static final Map<String, Integer> COUPONS = Map.of(
            "COZY", 10, "MATCHA", 15, "COFFEE", 20);

    public static String normalize(String code) {
        if (code == null || !code.matches("[A-Za-z]{1,50}")) {
            throw new BadRequestException("A kuponkód kizárólag betűkből állhat.");
        }
        String normalized = code.toUpperCase(Locale.ROOT);
        if (!COUPONS.containsKey(normalized)) {
            throw new BadRequestException("Érvénytelen kuponkód.");
        }
        return normalized;
    }

    public static int percent(String code) {
        return code == null ? 0 : COUPONS.get(normalize(code));
    }

    public static BigDecimal discount(BigDecimal subtotal, String code) {
        return subtotal.multiply(BigDecimal.valueOf(percent(code)))
                .movePointLeft(2).setScale(0, RoundingMode.HALF_UP);
    }
}
