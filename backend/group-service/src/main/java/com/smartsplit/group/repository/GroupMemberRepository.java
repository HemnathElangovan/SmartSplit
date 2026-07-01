package com.smartsplit.group.repository;

import com.smartsplit.group.entity.GroupMember;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GroupMemberRepository extends JpaRepository<GroupMember, String> {

    Optional<GroupMember> findByGroupIdAndUserId(String groupId, String userId);

    List<GroupMember> findByGroupId(String groupId);

    Page<GroupMember> findByGroupId(String groupId, Pageable pageable);

    boolean existsByGroupIdAndUserId(String groupId, String userId);

    void deleteByGroupIdAndUserId(String groupId, String userId);

    long countByGroupId(String groupId);

    Page<GroupMember> findByUserId(String userId, Pageable pageable);
}
