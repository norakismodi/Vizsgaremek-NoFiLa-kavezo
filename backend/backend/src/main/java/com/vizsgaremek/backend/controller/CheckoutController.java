package com.vizsgaremek.backend.controller;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.http.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.support.GeneratedKeyHolder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import com.vizsgaremek.backend.exception.BadRequestException;
import com.vizsgaremek.backend.service.CouponService;
import java.math.BigDecimal;
import java.sql.*;
import java.util.*;
@RestController @RequestMapping("/api/orders")
public class CheckoutController {
    private final JdbcTemplate db;
    public CheckoutController(JdbcTemplate db){this.db=db;}
    public record Item(@NotNull @Positive Integer id,@NotNull @Min(1) @Max(99) Integer quantity){}
    public record Checkout(@NotBlank @Pattern(regexp="[0-9a-fA-F-]{36}") String request_id,
        @NotBlank @Size(max=80) String firstname,@NotBlank @Size(max=80) String lastname,
        @NotBlank @Email @Size(max=254) String email,@NotBlank @Size(min=6,max=30) String phone,
        @NotBlank @Pattern(regexp="[0-9]{4}") String zip,@NotBlank @Size(max=100) String city,
        @NotBlank @Size(max=200) String street,@Size(max=500) String note,
        @NotBlank @Pattern(regexp="cod|card_demo") String payment,@AssertTrue boolean demo_ack,
        @Pattern(regexp="[A-Za-z]{1,50}", message="A kuponkód kizárólag betűkből állhat") String coupon_code,
        @NotEmpty @Size(max=80) List<@Valid Item> items){}
    private Integer user(HttpServletRequest req){return (Integer)req.getSession(false).getAttribute("userId");}
    @PostMapping @Transactional
    public ResponseEntity<?> place(@Valid @RequestBody Checkout c,HttpServletRequest req){
        int uid=user(req);
        db.queryForObject("SELECT id FROM registration WHERE id=? FOR UPDATE",Integer.class,uid);
        var previous=db.queryForList("SELECT id FROM orders WHERE user_id=? AND request_id=?",uid,c.request_id());
        if(!previous.isEmpty())return ResponseEntity.ok(Map.of("order",order(((Number)previous.get(0).get("id")).intValue())));
        var quantities=new TreeMap<Integer,Integer>();
        for(Item item:c.items()) {if(item==null)throw new BadRequestException("Érvénytelen tétel.");if(quantities.putIfAbsent(item.id(),item.quantity())!=null)throw new BadRequestException("Ismételt termék.");}
        var prices=new HashMap<Integer,Integer>();int subtotal=0;
        for(var e:quantities.entrySet()){
            var rows=db.queryForList("SELECT price,stock,name FROM products WHERE id=? AND (is_deleted=0 OR is_deleted IS NULL) FOR UPDATE",e.getKey());
            if(rows.isEmpty())throw new BadRequestException("Nem elérhető termék.");
            var row=rows.get(0);int price=((Number)row.get("price")).intValue();
            if(((Number)row.get("stock")).intValue()<e.getValue())throw new BadRequestException("Nincs elegendő készlet: "+row.get("name"));
            prices.put(e.getKey(),price);subtotal=Math.addExact(subtotal,Math.multiplyExact(price,e.getValue()));
        }
        String coupon = c.coupon_code()==null ? null : CouponService.normalize(c.coupon_code());
        int discount=CouponService.discount(BigDecimal.valueOf(subtotal),coupon).intValueExact();
        int shipping=subtotal>=15000?0:1490,total=subtotal-discount+shipping;
        var key=new GeneratedKeyHolder();
        db.update(con->{var p=con.prepareStatement("INSERT INTO orders(user_id,status,total_price,request_id,shipping,coupon_code,payment,checkout_name,checkout_email,phone,zip,city,street,note,is_deleted) VALUES (?,'függőben',?,?,?,?,?,?,?,?,?,?,?,?,0)",Statement.RETURN_GENERATED_KEYS);
            Object[] args={uid,total,c.request_id(),shipping,coupon,c.payment(),c.lastname()+" "+c.firstname(),c.email(),c.phone(),c.zip(),c.city(),c.street(),c.note()};
            for(int i=0;i<args.length;i++)p.setObject(i+1,args[i]);return p;},key);
        int id=Objects.requireNonNull(key.getKey()).intValue();
        for(var e:quantities.entrySet()){
            db.update("INSERT INTO order_items(order_id,product_id,quantity,unit_price,is_deleted) VALUES (?,?,?,?,0)",id,e.getKey(),e.getValue(),prices.get(e.getKey()));
            db.update("UPDATE products SET stock=stock-? WHERE id=?",e.getValue(),e.getKey());
            db.update("UPDATE bag_items SET mennyiseg=GREATEST(0,mennyiseg-?) WHERE kosar_id IN (SELECT id FROM bag WHERE user_id=?) AND termek_id=?",e.getValue(),uid,e.getKey());
        }
        db.update("DELETE FROM bag_items WHERE mennyiseg=0 AND kosar_id IN (SELECT id FROM bag WHERE user_id=?)",uid);
        db.update("UPDATE bag SET kuponkod=NULL WHERE user_id=?",uid);
        return ResponseEntity.status(201).body(Map.of("order",order(id)));
    }
    @GetMapping @Transactional(readOnly=true) public Map<String,Object> history(HttpServletRequest req){
        var ids=db.queryForList("SELECT id FROM orders WHERE user_id=? AND (is_deleted=0 OR is_deleted IS NULL) ORDER BY id DESC",Integer.class,user(req));
        return Map.of("orders",ids.stream().map(this::order).toList());
    }
    private Map<String,Object> order(int id){
        var r=db.queryForMap("SELECT id,status,total_price,shipping,coupon_code,payment,UNIX_TIMESTAMP(created_at) AS created_at FROM orders WHERE id=?",id);
        int total=((Number)r.get("total_price")).intValue(),shipping=((Number)r.get("shipping")).intValue();
        var out=new LinkedHashMap<String,Object>();
        out.put("number",String.format("CC-%06d",id));out.put("created_at",r.get("created_at"));
        out.put("status",r.get("status"));out.put("total",total);out.put("shipping",shipping);out.put("coupon_code",r.get("coupon_code"));out.put("payment",r.get("payment"));
        var items=db.queryForList("SELECT i.product_id AS id,p.name,i.quantity,i.unit_price AS price FROM order_items i JOIN products p ON p.id=i.product_id WHERE i.order_id=? AND (i.is_deleted=0 OR i.is_deleted IS NULL)",id);
        int subtotal=items.stream().mapToInt(i->((Number)i.get("quantity")).intValue()*((Number)i.get("price")).intValue()).sum();
        out.put("items",items);out.put("subtotal",subtotal);out.put("discount",Math.max(0,subtotal+shipping-total));
        return out;
    }
}
