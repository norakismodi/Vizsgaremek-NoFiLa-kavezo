package com.vizsgaremek.backend.controller;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;
import org.springframework.http.*;
import tools.jackson.databind.ObjectMapper;
import java.util.*;
@RestController
public class StorefrontController {
    private final JdbcTemplate db; private final ObjectMapper json;
    public StorefrontController(JdbcTemplate db,ObjectMapper json){this.db=db;this.json=json;}
    @GetMapping(value="/termekek.js",produces="application/javascript;charset=UTF-8")
    public ResponseEntity<String> catalog(){
        var groups=new LinkedHashMap<String,List<Map<String,Object>>>();
        var keys=List.of("kaveTermekek","matchaTermekek","kakaoTermekek","kiegeszitoTermekek");
        keys.forEach(k->groups.put(k,new ArrayList<>()));
        db.query("SELECT id,category_id,name,description,price,image_url,stock,recommendation,subcategory FROM products WHERE is_deleted=0 OR is_deleted IS NULL ORDER BY id",rs->{
            int c=rs.getInt("category_id");if(c<1||c>4)return;
            var p=new LinkedHashMap<String,Object>();
            p.put("id",rs.getInt("id"));p.put("nev",rs.getString("name"));p.put("leiras",rs.getString("description"));
            p.put("ar",rs.getInt("price"));p.put("kep",rs.getString("image_url"));p.put("keszlet",rs.getInt("stock"));
            p.put("ajanlas",rs.getString("recommendation"));String sub=rs.getString("subcategory");if(sub!=null)p.put("kategoria",sub);
            groups.get(keys.get(c-1)).add(p);
        });
        return ResponseEntity.ok().cacheControl(CacheControl.noStore()).body("const CozyTermekek = "+json.writeValueAsString(groups)+";");
    }
    @GetMapping("/") public ResponseEntity<Void> home(){return ResponseEntity.status(302).header("Location","/home.html").build();}
}
