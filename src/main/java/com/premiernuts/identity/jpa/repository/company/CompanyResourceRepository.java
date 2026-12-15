package com.premiernuts.identity.jpa.repository.company;

import com.premiernuts.identity.jpa.domain.company.CompanyResource;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CompanyResourceRepository extends JpaRepository<CompanyResource, Long> {

    List<CompanyResource> findAllByCompanyIdAndStatusOrderByDisplayOrderAscIdAsc(Long companyId, String status);
}
