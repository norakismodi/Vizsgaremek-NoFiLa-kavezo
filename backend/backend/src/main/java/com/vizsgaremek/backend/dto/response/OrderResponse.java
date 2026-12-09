package com.vizsgaremek.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@Setter
@AllArgsConstructor
@Builder
public class OrderResponse {
    private Integer id;
    private Integer userId;
    private String status;
    private BigDecimal totalPrice;
    private String couponCode;
    private LocalDateTime createdAt;
    private List<OrderItemResponse> items;
}
