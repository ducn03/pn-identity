package com.premiernuts.identity.jpa.domain.company;

import com.premiernuts.identity.jpa.domain.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "M_COMPANY")
@Getter
@Setter
public class Company extends BaseEntity {

    @Column(name = "code", nullable = false, unique = true, length = 50)
    private String code;

    @Column(name = "name", nullable = false, length = 150)
    private String name;

    @Column(name = "slogan", length = 255)
    private String slogan;

    @Column(name = "branch_name", length = 100)
    private String branchName;

    @Column(name = "tax_code", length = 50)
    private String taxCode;

    @Column(name = "email", length = 100)
    private String email;

    @Column(name = "phone", length = 20)
    private String phone;

    @Column(name = "address", length = 255)
    private String address;

    @Column(name = "website", length = 100)
    private String website;

    @Column(name = "description", columnDefinition = "TEXT")
    private String description;

    @Column(name = "vision", columnDefinition = "TEXT")
    private String vision;

    @Column(name = "mission", columnDefinition = "TEXT")
    private String mission;

    @Column(name = "core_values", columnDefinition = "TEXT")
    private String coreValues;
}
