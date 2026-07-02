-- MySQL reserves GROUP/GROUPS; Hibernate emits unquoted identifiers that break on `groups`.
ALTER TABLE `groups` RENAME TO sm_groups;
