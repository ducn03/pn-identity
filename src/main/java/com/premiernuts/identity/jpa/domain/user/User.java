package com.premiernuts.identity.jpa.domain.user;

import com.premiernuts.identity.jpa.domain.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;
import lombok.ToString;

import java.time.Instant;

@Entity
@Table(name = "T_USER")
@Getter
@Setter
@ToString(exclude = {"passwordHash"})
public class User extends BaseEntity {

    @Column(name = "company_id", nullable = false)
    private Long companyId;

    @Column(name = "department_id")
    private Long departmentId;

    @Column(name = "role_id")
    private Long roleId;

    @Column(name = "manager_id")
    private Long managerId;

    @Column(name = "username", nullable = false, unique = true, length = 50)
    private String username;

    @Column(name = "password_hash", nullable = false, length = 255)
    private String passwordHash;

    @Column(name = "full_name", nullable = false, length = 100)
    private String fullName;

    @Column(name = "email", unique = true, length = 100)
    private String email;

    @Column(name = "phone", length = 20)
    private String phone;

    @Column(name = "avatar_url", length = 255)
    private String avatarUrl;

    @Column(name = "job_title", length = 150)
    private String jobTitle;

    @Column(name = "team_name", length = 100)
    private String teamName;

    @Column(name = "employment_type", length = 30)
    private String employmentType;

    @Column(name = "responsibilities", columnDefinition = "TEXT")
    private String responsibilities;

    @Column(name = "coordination", length = 255)
    private String coordination;

    @Column(name = "last_login_at")
    private Instant lastLoginAt;
}
