package com.premiernuts.identity.core.security;

import com.premiernuts.identity.core.constants.SecurityConstants;
import com.premiernuts.identity.core.enums.ETokenType;
import com.premiernuts.identity.core.utils.DateTimeHelper;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.ExpiredJwtException;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.Date;
import java.util.List;

@Slf4j
@Component
public class JwtHelper {

    private final SecretKey signingKey;
    private final long accessTokenExpirationMs;
    private final long refreshTokenExpirationMs;

    public JwtHelper(
            @Value("${pn.jwt.secret-key}") String secretKey,
            @Value("${pn.jwt.access-token-expiration:86400000}") long accessTokenExpirationMs,
            @Value("${pn.jwt.refresh-token-expiration:604800000}") long refreshTokenExpirationMs
    ) {
        this.signingKey = Keys.hmacShaKeyFor(secretKey.getBytes(StandardCharsets.UTF_8));
        this.accessTokenExpirationMs = accessTokenExpirationMs;
        this.refreshTokenExpirationMs = refreshTokenExpirationMs;
    }

    public String generateAccessToken(Long userId, String username, Long companyId, List<String> roles, List<String> permissions) {
        Instant now = DateTimeHelper.now();
        Instant expiry = now.plusMillis(accessTokenExpirationMs);

        return Jwts.builder()
                .subject(username)
                .claim(SecurityConstants.CLAIM_USER_ID, userId)
                .claim(SecurityConstants.CLAIM_COMPANY_ID, companyId)
                .claim(SecurityConstants.CLAIM_ROLES, roles)
                .claim(SecurityConstants.CLAIM_PERMISSIONS, permissions)
                .claim(SecurityConstants.CLAIM_TYPE, ETokenType.ACCESS.name())
                .issuedAt(Date.from(now))
                .expiration(Date.from(expiry))
                .signWith(signingKey)
                .compact();
    }

    public String generateRefreshToken(Long userId, String username) {
        Instant now = DateTimeHelper.now();
        Instant expiry = now.plusMillis(refreshTokenExpirationMs);

        return Jwts.builder()
                .subject(username)
                .claim(SecurityConstants.CLAIM_USER_ID, userId)
                .claim(SecurityConstants.CLAIM_TYPE, ETokenType.REFRESH.name())
                .issuedAt(Date.from(now))
                .expiration(Date.from(expiry))
                .signWith(signingKey)
                .compact();
    }

    public Claims extractClaims(String token) {
        return Jwts.parser()
                .verifyWith(signingKey)
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public boolean validateToken(String token) {
        try {
            extractClaims(token);
            return true;
        } catch (ExpiredJwtException e) {
            log.warn("JWT token expired: {}", e.getMessage());
        } catch (Exception e) {
            log.warn("Invalid JWT token: {}", e.getMessage());
        }
        return false;
    }

    @SuppressWarnings("unchecked")
    public UserPrincipal extractPrincipal(String token) {
        Claims claims = extractClaims(token);
        Number userIdNum = claims.get(SecurityConstants.CLAIM_USER_ID, Number.class);
        Long userId = null;
        if (userIdNum != null) {
            userId = userIdNum.longValue();
        }
        String username = claims.getSubject();
        Number companyIdNum = claims.get(SecurityConstants.CLAIM_COMPANY_ID, Number.class);
        Long companyId = null;
        if (companyIdNum != null) {
            companyId = companyIdNum.longValue();
        }
        List<String> roles = claims.get(SecurityConstants.CLAIM_ROLES, List.class);
        List<String> permissions = claims.get(SecurityConstants.CLAIM_PERMISSIONS, List.class);
        return new UserPrincipal(userId, username, companyId, roles, permissions);
    }
}
