package com.smartsplit.expense.repository;

import com.smartsplit.expense.entity.Expense;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

public final class ExpenseSpecifications {

    private ExpenseSpecifications() {
    }

    public static Specification<Expense> withFilters(
            String groupId,
            String shopId,
            String category,
            LocalDate from,
            LocalDate to,
            String search,
            String currentUserId) {
        return (root, query, cb) -> {
            List<jakarta.persistence.criteria.Predicate> predicates = new ArrayList<>();

            var participantJoin = root.join("participants");
            predicates.add(cb.or(
                    cb.equal(root.get("paidByUserId"), currentUserId),
                    cb.equal(root.get("createdByUserId"), currentUserId),
                    cb.equal(participantJoin.get("userId"), currentUserId)));

            if (StringUtils.hasText(groupId)) {
                predicates.add(cb.equal(root.get("groupId"), groupId));
            }
            if (StringUtils.hasText(shopId)) {
                predicates.add(cb.equal(root.get("shopId"), shopId));
            }
            if (StringUtils.hasText(category)) {
                predicates.add(cb.equal(root.get("category"), category));
            }
            if (from != null) {
                predicates.add(cb.greaterThanOrEqualTo(root.get("expenseDate"), from));
            }
            if (to != null) {
                predicates.add(cb.lessThanOrEqualTo(root.get("expenseDate"), to));
            }
            if (StringUtils.hasText(search)) {
                String pattern = "%" + search.toLowerCase() + "%";
                predicates.add(cb.or(
                        cb.like(cb.lower(root.get("title")), pattern),
                        cb.like(cb.lower(root.get("notes")), pattern),
                        cb.like(cb.lower(root.get("shopName")), pattern)));
            }

            query.distinct(true);
            return cb.and(predicates.toArray(new jakarta.persistence.criteria.Predicate[0]));
        };
    }
}
