package com.chicagopizza;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.math.BigDecimal;
import java.util.*;
@RestController @RequestMapping("/api") public class OrderController {
 private final PizzaRepository pizzas; private final OrderRepository orders;
 public OrderController(PizzaRepository pizzas,OrderRepository orders){this.pizzas=pizzas;this.orders=orders;}
 @GetMapping("/menu") public List<Pizza> menu(){return pizzas.findAll();}
 public record CreateOrder(@NotNull Long pizzaId,@NotBlank String customerName,@NotBlank String phone,@NotBlank String address,@NotNull @Min(1) @Max(20) Integer quantity,@NotBlank String size,List<String> toppings) {}
 @PostMapping("/orders") @ResponseStatus(HttpStatus.CREATED) public PizzaOrder order(@Valid @RequestBody CreateOrder request){
  Pizza pizza=pizzas.findById(request.pizzaId()).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"Pizza not found"));
  if(!List.of("SMALL","MEDIUM","LARGE").contains(request.size()))throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Invalid size");
  List<String> allowed=List.of("Extra Cheese","Pepperoni","Sausage","Mushrooms","Spinach","Giardiniera");
  List<String> toppings=request.toppings()==null?List.of():request.toppings();
  if(toppings.size()>6||!allowed.containsAll(toppings))throw new ResponseStatusException(HttpStatus.BAD_REQUEST,"Invalid toppings");
  BigDecimal multiplier=switch(request.size()){case "SMALL"->new BigDecimal("0.85");case "LARGE"->new BigDecimal("1.25");default->BigDecimal.ONE;};
  PizzaOrder o=new PizzaOrder();o.customerName=request.customerName().trim();o.phone=request.phone().trim();o.address=request.address().trim();o.pizzaName=pizza.name;o.quantity=request.quantity();o.size=request.size();o.toppings=String.join(", ",toppings);
  o.total=pizza.price.multiply(multiplier).add(new BigDecimal("1.75").multiply(BigDecimal.valueOf(toppings.size()))).multiply(BigDecimal.valueOf(o.quantity)).setScale(2,java.math.RoundingMode.HALF_UP);
  return orders.save(o);
 }
 @GetMapping("/orders/{id}") public PizzaOrder status(@PathVariable Long id){return orders.findById(id).orElseThrow(()->new ResponseStatusException(HttpStatus.NOT_FOUND,"Order not found"));}
}
