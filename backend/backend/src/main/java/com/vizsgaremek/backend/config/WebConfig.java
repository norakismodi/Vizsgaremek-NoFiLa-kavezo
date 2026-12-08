package com.vizsgaremek.backend.config;
import com.vizsgaremek.backend.repository.UserRepository;
import com.vizsgaremek.backend.model.Role;
import jakarta.servlet.http.*;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.*;
@Configuration
public class WebConfig implements WebMvcConfigurer {
    private final UserRepository users;
    public WebConfig(UserRepository users) { this.users=users; }
    @Override public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override public boolean preHandle(HttpServletRequest req,HttpServletResponse res,Object handler) throws Exception {
                String path=req.getRequestURI(), method=req.getMethod();
                boolean read=method.equals("GET") || method.equals("HEAD");
                res.setHeader("Cache-Control","no-store");
                if (!read) {
                    String origin=req.getHeader("Origin");
                    String expected=req.getScheme()+"://"+req.getHeader("Host");
                    if ("cross-site".equals(req.getHeader("Sec-Fetch-Site")) || (origin!=null && !origin.equals(expected))) return deny(res,403,"Érvénytelen kérés.");
                    String type=req.getContentType();
                    if ((method.equals("POST")||method.equals("PUT")||method.equals("PATCH")) && (type==null||!type.toLowerCase(java.util.Locale.ROOT).startsWith("application/json"))) return deny(res,415,"JSON kérés szükséges.");
                }
                if (path.equals("/api/auth/register") || path.equals("/api/auth/login") || path.equals("/api/auth/me") || path.equals("/api/auth/logout") || path.equals("/api/auth/google/config") ||
                    (read && (path.startsWith("/api/coupons/") || path.equals("/api/products") || path.startsWith("/api/products/") || path.equals("/api/categories") || path.startsWith("/api/categories/")))) return true;
                HttpSession session=req.getSession(false);
                Integer id=session==null?null:(Integer)session.getAttribute("userId");
                if(id==null) return deny(res,401,"Jelentkezz be.");
                var user=users.findActiveById(id);
                if(user.isEmpty()) return deny(res,401,"Jelentkezz be.");
                if(path.equals("/api/orders") || path.equals("/api/storefront/state") || path.equals("/api/storefront/cart") || path.equals("/api/storefront/favorites") || (path.equals("/api/bags/"+id) || path.startsWith("/api/bags/"+id+"/"))) return true;
                if(user.get().getRole()==Role.admin) return true;
                return deny(res,403,"Nincs jogosultságod.");
            }
        }).addPathPatterns("/api/**");
    }
    private boolean deny(HttpServletResponse res,int status,String message) throws java.io.IOException {
        res.setStatus(status); res.setContentType("application/json;charset=UTF-8");
        res.getWriter().write("{\"error\":\""+message+"\"}"); return false;
    }
}
