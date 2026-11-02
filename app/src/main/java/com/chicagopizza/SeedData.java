package com.chicagopizza;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
@Configuration public class SeedData {
 @Bean CommandLineRunner seed(PizzaRepository pizzas){return args->{if(pizzas.count()==0){
 pizzas.save(new Pizza("The Chicago Classic","Italian sausage, mozzarella, chunky tomato sauce","24.00"));
 pizzas.save(new Pizza("Windy City Pepperoni","Thick-cut pepperoni, mozzarella, deep-dish crust","25.00"));
 pizzas.save(new Pizza("South Side Supreme","Sausage, peppers, mushrooms, onions","28.00"));
 pizzas.save(new Pizza("Lakefront Garden","Spinach, mushrooms, peppers, mozzarella","23.00"));
 pizzas.save(new Pizza("The Big Cheese","Mozzarella, provolone, parmesan, rich tomato sauce","22.00"));
 } }; }
}
