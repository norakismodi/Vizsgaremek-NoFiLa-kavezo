package com.vizsgaremek.backend.repository;

import com.vizsgaremek.backend.model.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Integer> {

    @Query("SELECT o FROM CustomerOrder o WHERE o.isDeleted = false OR o.isDeleted IS NULL ORDER BY o.createdAt DESC, o.id DESC")
    List<Order> findAllActive();

    @Query("SELECT o FROM CustomerOrder o WHERE o.userId = :userId AND (o.isDeleted = false OR o.isDeleted IS NULL) ORDER BY o.createdAt DESC, o.id DESC")
    List<Order> findActiveByUserId(@Param("userId") Integer userId);

    @Query("SELECT o FROM CustomerOrder o WHERE o.id = :id AND (o.isDeleted = false OR o.isDeleted IS NULL)")
    Optional<Order> findActiveById(@Param("id") Integer id);
}
