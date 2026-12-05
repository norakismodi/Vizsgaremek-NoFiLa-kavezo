package com.vizsgaremek.backend.controller;
import com.vizsgaremek.backend.dto.request.*;
import com.vizsgaremek.backend.dto.response.UserResponse;
import com.vizsgaremek.backend.service.*;
import jakarta.servlet.http.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.*;
import org.springframework.web.bind.annotation.*;
import java.util.*;
@RestController @RequestMapping("/api/auth") @RequiredArgsConstructor
public class AuthController {
    private final AuthService authService;
    private final UserService userService;
    @PostMapping("/register") public ResponseEntity<?> register(@Valid @RequestBody CreateUserRequest request) {
        userService.createUser(request); return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("ok",true));
    }
    @PostMapping("/login") public Map<String,Object> login(@Valid @RequestBody LoginRequest request,HttpServletRequest req) {
        UserResponse user=authService.login(request);
        HttpSession old=req.getSession(false); if(old!=null) old.invalidate();
        req.getSession(true).setAttribute("userId",user.getId());
        return Map.of("user",view(user));
    }
    @GetMapping("/me") public Map<String,Object> me(HttpServletRequest req) {
        Map<String,Object> result=new HashMap<>();
        HttpSession s=req.getSession(false); Integer id=s==null?null:(Integer)s.getAttribute("userId");
        Object user=null;
        if(id!=null) try {user=view(userService.getById(id));} catch(com.vizsgaremek.backend.exception.ResourceNotFoundException e){s.invalidate();}
        result.put("user",user); return result;
    }
    @PostMapping("/logout") public Map<String,Object> logout(HttpServletRequest req){
        HttpSession s=req.getSession(false); if(s!=null)s.invalidate(); return Collections.singletonMap("user",null);
    }
    @GetMapping("/google/config") public Map<String,Object> google(){return Map.of("enabled",false);}
    private Map<String,Object> view(UserResponse u){return Map.of("id",u.getId(),"username",u.getUsername(),"firstname",u.getFirstName(),"lastname",u.getLastName(),"email",u.getEmail());}
}
