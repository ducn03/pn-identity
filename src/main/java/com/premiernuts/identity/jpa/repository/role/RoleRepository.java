package com.premiernuts.identity.jpa.repository.role;

import com.premiernuts.identity.jpa.domain.role.Role;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RoleRepository extends JpaRepository<Role, Long> {

    List<Role> findAllByIdIn(List<Long> ids);

    List<Role> findAllByLevelGreaterThanEqualAndStatusOrderByLevelAscIdAsc(Integer level, String status);
}
