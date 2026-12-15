package com.premiernuts.identity.jpa.domain.company;

import com.premiernuts.identity.jpa.domain.BaseEntity;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "M_COMPANY_RESOURCE")
@Getter
@Setter
public class CompanyResource extends BaseEntity {

    @Column(name = "company_id", nullable = false)
    private Long companyId;

    @Column(name = "department_id")
    private Long departmentId;

    @Column(name = "category", nullable = false, length = 30)
    private String category;

    @Column(name = "code", nullable = false, unique = true, length = 50)
    private String code;

    @Column(name = "name", nullable = false, length = 150)
    private String name;

    @Column(name = "description", length = 255)
    private String description;

    @Column(name = "owner_name", length = 150)
    private String ownerName;

    @Column(name = "url", length = 500)
    private String url;

    @Column(name = "note", length = 255)
    private String note;

    @Column(name = "display_order", nullable = false)
    private Integer displayOrder = 0;
}
