package com.smartsplit.group.repository;

import com.smartsplit.group.entity.GroupInvitation;
import com.smartsplit.group.entity.GroupInvitationStatus;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface GroupInvitationRepository extends JpaRepository<GroupInvitation, String> {

    List<GroupInvitation> findByInviteeIdAndStatus(String inviteeId, GroupInvitationStatus status);

    Optional<GroupInvitation> findByIdAndInviteeId(String id, String inviteeId);

    boolean existsByGroupIdAndInviteeIdAndStatus(
            String groupId, String inviteeId, GroupInvitationStatus status);
}
