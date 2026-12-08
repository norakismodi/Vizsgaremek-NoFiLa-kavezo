package com.vizsgaremek.backend.controller;

import com.vizsgaremek.backend.service.CouponService;
import org.springframework.web.bind.annotation.*;
import java.util.Map;

@RestController
@RequestMapping("/api/coupons")
public class CouponController {
    @GetMapping("/{code}")
    public Map<String, Object> validate(@PathVariable String code) {
        String normalized = CouponService.normalize(code);
        return Map.of("code", normalized, "percent", CouponService.percent(normalized));
    }
}
