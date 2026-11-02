package com.chicagopizza;
import jakarta.persistence.*;
import java.math.BigDecimal;
@Entity public class Pizza {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) public Long id;
 @Column(nullable=false) public String name;
 @Column(length=1000) public String description;
 @Column(nullable=false) public BigDecimal price;
 public Pizza() {} public Pizza(String name,String description,String price){this.name=name;this.description=description;this.price=new BigDecimal(price);}
}
