package com.chicagopizza;
import org.springframework.data.jpa.repository.JpaRepository;
public interface OrderRepository extends JpaRepository<PizzaOrder,Long> {}
