package com.vizsgaremek.backend.repository;

import com.vizsgaremek.backend.model.OrderItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface OrderItemRepository extends JpaRepository<OrderItem, Integer> {

    @Query("SELECT i FROM OrderItem i WHERE i.orderId = :orderId AND (i.isDeleted = false OR i.isDeleted IS NULL) ORDER BY i.id")
    List<OrderItem> findActiveByOrderId(@Param("orderId") Integer orderId);
}
