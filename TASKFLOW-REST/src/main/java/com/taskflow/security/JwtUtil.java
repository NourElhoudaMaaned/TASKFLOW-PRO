
package com.taskflow.security;

import io.github.cdimascio.dotenv.Dotenv;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import io.jsonwebtoken.security.Keys;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;

public class JwtUtil {

    private static final Dotenv dotenv = Dotenv.configure()
            .directory("C:/Users/hp/Downloads/To-Do-List/TASKFLOW-REST")
            .ignoreIfMissing()
            .load();

    private static final String SECRET = dotenv.get("JWT_SECRET");

    private static final long EXPIRATION = Long.parseLong(
            dotenv.get("JWT_EXPIRATION", "86400000")
    );

    private static SecretKey getSigningKey() {

        if (SECRET == null || SECRET.length() < 32) {
            throw new IllegalStateException(
                    "JWT_SECRET must contain at least 32 characters."
            );
        }

        return Keys.hmacShaKeyFor(
                SECRET.getBytes(StandardCharsets.UTF_8)
        );
    }

    public static String generateToken(int userId, String email) {

        Date now = new Date();
        Date expiration = new Date(now.getTime() + EXPIRATION);

        return Jwts.builder()
                .setSubject(String.valueOf(userId))
                .claim("email", email)
                .setIssuedAt(now)
                .setExpiration(expiration)
                .signWith(getSigningKey(), SignatureAlgorithm.HS256)
                .compact();
    }

    public static int getUserIdFromToken(String token) {

        String subject = getClaims(token).getSubject();

        return Integer.parseInt(subject);
    }

    public static String getEmailFromToken(String token) {

        return getClaims(token).get("email", String.class);
    }

    public static boolean validateToken(String token) {

        try {
            getClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    private static Claims getClaims(String token) {

        return Jwts.parserBuilder()
                .setSigningKey(getSigningKey())
                .build()
                .parseClaimsJws(token)
                .getBody();
    }
}
