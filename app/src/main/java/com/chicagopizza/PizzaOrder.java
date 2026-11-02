package com.chicagopizza;
import jakarta.persistence.*;
import java.math.BigDecimal;
import java.time.Instant;
@Entity @Table(name="pizza_orders") public class PizzaOrder {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) public Long id;
 @Column(nullable=false) public String customerName;
 @Column(nullable=false) public String phone;
 @Column(nullable=false) public String address;
 @Column(nullable=false) public String pizzaName;
 @Column(nullable=false) public Integer quantity;
 @Column(nullable=false) public String size;
 @Column(nullable=false) public String toppings;
 @Column(nullable=false) public BigDecimal total;
 @Column(nullable=false) public String status="RECEIVED";
 @Column(nullable=false) public Instant createdAt=Instant.now();
}
