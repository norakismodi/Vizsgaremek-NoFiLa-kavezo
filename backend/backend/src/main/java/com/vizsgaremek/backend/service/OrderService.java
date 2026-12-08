package com.vizsgaremek.backend.service;

import com.vizsgaremek.backend.dto.request.UpdateOrderStatusRequest;
import com.vizsgaremek.backend.dto.response.OrderItemResponse;
import com.vizsgaremek.backend.dto.response.OrderResponse;
import com.vizsgaremek.backend.exception.BadRequestException;
import com.vizsgaremek.backend.exception.ResourceNotFoundException;
import com.vizsgaremek.backend.model.Bag;
import com.vizsgaremek.backend.model.BagItem;
import com.vizsgaremek.backend.model.Order;
import com.vizsgaremek.backend.model.OrderItem;
import com.vizsgaremek.backend.model.Product;
import com.vizsgaremek.backend.repository.BagItemRepository;
import com.vizsgaremek.backend.repository.BagRepository;
import com.vizsgaremek.backend.repository.OrderItemRepository;
import com.vizsgaremek.backend.repository.OrderRepository;
import com.vizsgaremek.backend.repository.ProductRepository;
import com.vizsgaremek.backend.repository.UserRepository;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class OrderService {
    private static final String STATUS_PENDING = "függőben";
    private static final String STATUS_CANCELLED = "lemondva";
    private static final List<String> STATUSES =
            List.of(STATUS_PENDING, "feldolgozás alatt", "kiszállítás alatt", "teljesítve", STATUS_CANCELLED);

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final BagRepository bagRepository;
    private final BagItemRepository bagItemRepository;
    private final ProductRepository productRepository;
    private final UserRepository userRepository;

    @Transactional
    public OrderResponse createOrder(Integer userId) {
        checkUser(userId);

        Bag bag = bagRepository.findFirstByUserId(userId)
                .orElseThrow(() -> new BadRequestException("A kosár üres, nem adható le rendelés"));
        List<BagItem> bagItems = bagItemRepository.findByBagId(bag.getId());
        if (bagItems.isEmpty()) {
            throw new BadRequestException("A kosár üres, nem adható le rendelés");
        }

        Map<Integer, Product> products = new HashMap<>();
        BigDecimal total = BigDecimal.ZERO;
        for (BagItem item : bagItems) {
            Product product = productRepository.findActiveById(item.getProductId())
                    .orElseThrow(() -> new BadRequestException(
                            "A kosárban lévő termék már nem elérhető (azonosító: " + item.getProductId() + ")"));
            if (item.getQuantity() > product.getStock()) {
                throw new BadRequestException("Nincs elég készlet: " + product.getName()
                        + " (elérhető: " + product.getStock() + ")");
            }
            products.put(product.getId(), product);
            total = total.add(product.getPrice().multiply(BigDecimal.valueOf(item.getQuantity())));
        }

        Order order = orderRepository.save(Order.builder()
                .userId(userId)
                .status(STATUS_PENDING)
                .totalPrice(total.subtract(CouponService.discount(total, bag.getCouponCode())))
                .couponCode(bag.getCouponCode())
                .isDeleted(false)
                .build());

        for (BagItem item : bagItems) {
            Product product = products.get(item.getProductId());
            orderItemRepository.save(OrderItem.builder()
                    .orderId(order.getId())
                    .productId(product.getId())
                    .quantity(item.getQuantity())
                    .unitPrice(product.getPrice())
                    .isDeleted(false)
                    .build());
            product.setStock(product.getStock() - item.getQuantity());
            productRepository.save(product);
        }

        bagItemRepository.deleteAll(bagItems);
        bag.setCouponCode(null);
        bagRepository.save(bag);

        return toResponseDto(order);
    }

    public List<OrderResponse> getAll() {
        return orderRepository.findAllActive().stream()
                .map(this::toResponseDto)
                .toList();
    }

    public List<OrderResponse> getByUser(Integer userId) {
        checkUser(userId);
        return orderRepository.findActiveByUserId(userId).stream()
                .map(this::toResponseDto)
                .toList();
    }

    public OrderResponse getById(Integer id) {
        return toResponseDto(findActive(id));
    }

    @Transactional
    public OrderResponse updateStatus(Integer id, UpdateOrderStatusRequest request) {
        Order order = findActive(id);
        String newStatus = request.getStatus();

        if (!STATUSES.contains(newStatus)) {
            throw new BadRequestException("Érvénytelen státusz. Elfogadott értékek: " + String.join(", ", STATUSES));
        }
        if (STATUS_CANCELLED.equals(order.getStatus())) {
            throw new BadRequestException("A lemondott rendelés státusza már nem módosítható");
        }
        if (STATUS_CANCELLED.equals(newStatus)) {
            restoreStock(order);
        }

        order.setStatus(newStatus);
        return toResponseDto(orderRepository.save(order));
    }

    @Transactional
    public void softDelete(Integer id) {
        Order order = findActive(id);
        order.setIsDeleted(true);
        order.setDeletedAt(LocalDateTime.now());
        orderRepository.save(order);
    }

    private void restoreStock(Order order) {
        for (OrderItem item : orderItemRepository.findActiveByOrderId(order.getId())) {
            productRepository.findById(item.getProductId()).ifPresent(product -> {
                product.setStock(product.getStock() + item.getQuantity());
                productRepository.save(product);
            });
        }
    }

    private Order findActive(Integer id) {
        return orderRepository.findActiveById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Nincs ilyen rendelés: " + id));
    }

    private void checkUser(Integer userId) {
        userRepository.findActiveById(userId)
                .orElseThrow(() -> new ResourceNotFoundException("Nincs ilyen felhasználó: " + userId));
    }

    private OrderResponse toResponseDto(Order order) {
        List<OrderItemResponse> items = orderItemRepository.findActiveByOrderId(order.getId()).stream()
                .map(item -> {
                    String productName = productRepository.findById(item.getProductId())
                            .map(Product::getName)
                            .orElse("(törölt termék)");
                    return OrderItemResponse.builder()
                            .id(item.getId())
                            .productId(item.getProductId())
                            .productName(productName)
                            .quantity(item.getQuantity())
                            .unitPrice(item.getUnitPrice())
                            .subtotal(item.getUnitPrice().multiply(BigDecimal.valueOf(item.getQuantity())))
                            .build();
                })
                .toList();

        return OrderResponse.builder()
                .id(order.getId())
                .userId(order.getUserId())
                .status(order.getStatus())
                .totalPrice(order.getTotalPrice())
                .couponCode(order.getCouponCode())
                .createdAt(order.getCreatedAt())
                .items(items)
                .build();
    }
}
