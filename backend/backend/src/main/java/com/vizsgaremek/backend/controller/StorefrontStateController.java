package com.vizsgaremek.backend.controller;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import com.vizsgaremek.backend.exception.BadRequestException;
import java.util.*;

@RestController @RequestMapping("/api/storefront")
public class StorefrontStateController {
    private final JdbcTemplate db;
    public StorefrontStateController(JdbcTemplate db){this.db=db;}
    public record CartItem(@NotNull @Positive Integer id,@NotNull @Min(1) @Max(99) Integer quantity){}
    public record Cart(@NotNull @Size(max=80) List<@NotNull @Valid CartItem> items){}
    public record Favorites(@NotNull @Size(max=80) List<@NotNull @Positive Integer> ids){}
    private int user(HttpServletRequest r){return (Integer)r.getSession(false).getAttribute("userId");}
    private void lockUser(int uid){db.queryForObject("SELECT id FROM registration WHERE id=? FOR UPDATE",Integer.class,uid);}
    private void checkProduct(int id){
        if(db.queryForObject("SELECT COUNT(*) FROM products WHERE id=? AND (is_deleted=0 OR is_deleted IS NULL)",Integer.class,id)!=1)
            throw new BadRequestException("Nem elérhető termék.");
    }
    private List<Map<String,Object>> cart(int uid){
        return db.queryForList("SELECT i.termek_id AS id,i.mennyiseg AS quantity FROM bag_items i JOIN bag b ON b.id=i.kosar_id JOIN products p ON p.id=i.termek_id WHERE b.user_id=? AND (p.is_deleted=0 OR p.is_deleted IS NULL) ORDER BY i.id",uid);
    }
    private List<Integer> favorites(int uid){
        return db.queryForList("SELECT f.product_id FROM favorites f JOIN products p ON p.id=f.product_id WHERE f.user_id=? AND (p.is_deleted=0 OR p.is_deleted IS NULL) ORDER BY f.product_id",Integer.class,uid);
    }
    @GetMapping("/state") @Transactional(readOnly=true) public Map<String,Object> state(HttpServletRequest r){
        int uid=user(r);return Map.of("cart",cart(uid),"favorites",favorites(uid));
    }
    @PutMapping("/cart") @Transactional public Map<String,Object> saveCart(@Valid @RequestBody Cart cart,HttpServletRequest r){
        int uid=user(r);lockUser(uid);
        var ids=new HashSet<Integer>();
        for(var item:cart.items()){if(!ids.add(item.id()))throw new BadRequestException("Ismételt termék.");checkProduct(item.id());}
        db.update("INSERT INTO bag(user_id) VALUES (?) ON DUPLICATE KEY UPDATE user_id=user_id",uid);
        int bag=db.queryForObject("SELECT id FROM bag WHERE user_id=?",Integer.class,uid);
        db.update("DELETE FROM bag_items WHERE kosar_id=?",bag);
        for(var item:cart.items())db.update("INSERT INTO bag_items(kosar_id,termek_id,mennyiseg) VALUES (?,?,?)",bag,item.id(),item.quantity());
        return Map.of("cart",cart(uid));
    }
    @PutMapping("/favorites") @Transactional public Map<String,Object> saveFavorites(@Valid @RequestBody Favorites f,HttpServletRequest r){
        int uid=user(r);lockUser(uid);
        var ids=new LinkedHashSet<>(f.ids());for(int id:ids)checkProduct(id);
        db.update("DELETE FROM favorites WHERE user_id=?",uid);
        for(int id:ids)db.update("INSERT INTO favorites(user_id,product_id) VALUES (?,?)",uid,id);
        return Map.of("favorites",favorites(uid));
    }
}
