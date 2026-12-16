package com.premiernuts.identity.jpa.repository.company;

import com.premiernuts.identity.jpa.domain.company.Company;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface CompanyRepository extends JpaRepository<Company, Long> {
}
