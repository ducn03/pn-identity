package com.premiernuts.identity.jpa.repository.role;

import com.premiernuts.identity.jpa.domain.role.Permission;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface PermissionRepository extends JpaRepository<Permission, Long> {
}
