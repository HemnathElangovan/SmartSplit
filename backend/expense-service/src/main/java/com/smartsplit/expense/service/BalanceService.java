package com.smartsplit.expense.service;

import com.smartsplit.expense.dto.request.ApplySettlementRequest;
import com.smartsplit.expense.dto.request.SettlementPaymentEntry;
import com.smartsplit.expense.dto.response.FriendBalanceResponse;
import com.smartsplit.expense.dto.response.GroupBalanceEntryResponse;
import com.smartsplit.expense.dto.response.GroupBalanceResponse;
import com.smartsplit.expense.dto.response.PersonalBalanceResponse;
import com.smartsplit.expense.entity.Expense;
import com.smartsplit.expense.entity.ExpenseBalanceEffect;
import com.smartsplit.expense.entity.ExpenseParticipant;
import com.smartsplit.expense.entity.FriendBalance;
import com.smartsplit.expense.entity.GroupDebt;
import com.smartsplit.expense.entity.PersonalBalance;
import com.smartsplit.expense.repository.ExpenseBalanceEffectRepository;
import com.smartsplit.expense.repository.FriendBalanceRepository;
import com.smartsplit.expense.repository.GroupDebtRepository;
import com.smartsplit.expense.repository.PersonalBalanceRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class BalanceService {

    private static final int SCALE = 2;
    private static final RoundingMode ROUNDING = RoundingMode.HALF_UP;

    private final ExpenseBalanceEffectRepository balanceEffectRepository;
    private final GroupDebtRepository groupDebtRepository;
    private final FriendBalanceRepository friendBalanceRepository;
    private final PersonalBalanceRepository personalBalanceRepository;

    @Transactional
    public void applyExpenseBalances(Expense expense) {
        reverseExpenseBalances(expense.getId());

        String payerId = expense.getPaidByUserId();
        String currency = expense.getCurrency();

        for (ExpenseParticipant participant : expense.getParticipants()) {
            if (participant.getUserId().equals(payerId)) {
                continue;
            }
            BigDecimal share = scale(participant.getShareAmount());
            if (share.compareTo(BigDecimal.ZERO) <= 0) {
                continue;
            }

            balanceEffectRepository.save(ExpenseBalanceEffect.builder()
                    .expenseId(expense.getId())
                    .groupId(expense.getGroupId())
                    .fromUserId(participant.getUserId())
                    .toUserId(payerId)
                    .amount(share)
                    .currency(currency)
                    .build());

            adjustGroupDebt(expense.getGroupId(), participant.getUserId(), payerId, share, currency);
            adjustFriendBalance(participant.getUserId(), payerId, share.negate(), currency);
            adjustFriendBalance(payerId, participant.getUserId(), share, currency);
            adjustPersonalBalance(participant.getUserId(), share, true, currency);
            adjustPersonalBalance(payerId, share, false, currency);
        }
    }

    @Transactional
    public void reverseExpenseBalances(String expenseId) {
        List<ExpenseBalanceEffect> effects = balanceEffectRepository.findByExpenseId(expenseId);
        for (ExpenseBalanceEffect effect : effects) {
            adjustGroupDebt(
                    effect.getGroupId(),
                    effect.getFromUserId(),
                    effect.getToUserId(),
                    effect.getAmount().negate(),
                    effect.getCurrency());
            adjustFriendBalance(
                    effect.getFromUserId(),
                    effect.getToUserId(),
                    effect.getAmount(),
                    effect.getCurrency());
            adjustFriendBalance(
                    effect.getToUserId(),
                    effect.getFromUserId(),
                    effect.getAmount().negate(),
                    effect.getCurrency());
            adjustPersonalBalance(
                    effect.getFromUserId(), effect.getAmount().negate(), true, effect.getCurrency());
            adjustPersonalBalance(
                    effect.getToUserId(), effect.getAmount().negate(), false, effect.getCurrency());
        }
        balanceEffectRepository.deleteByExpenseId(expenseId);
    }

    @Transactional(readOnly = true)
    public PersonalBalanceResponse getPersonalBalance(String userId) {
        PersonalBalance balance = personalBalanceRepository.findById(userId)
                .orElse(PersonalBalance.builder()
                        .userId(userId)
                        .totalOwedToMe(BigDecimal.ZERO)
                        .totalIOwe(BigDecimal.ZERO)
                        .currency("USD")
                        .build());
        return PersonalBalanceResponse.builder()
                .userId(balance.getUserId())
                .totalOwedToMe(balance.getTotalOwedToMe())
                .totalIOwe(balance.getTotalIOwe())
                .netBalance(balance.getNetBalance())
                .currency(balance.getCurrency())
                .updatedAt(balance.getUpdatedAt())
                .build();
    }

    @Transactional(readOnly = true)
    public List<FriendBalanceResponse> getFriendBalances(String userId) {
        return friendBalanceRepository.findByUserId(userId).stream()
                .filter(balance -> balance.getAmount().compareTo(BigDecimal.ZERO) != 0)
                .map(balance -> FriendBalanceResponse.builder()
                        .friendUserId(balance.getFriendUserId())
                        .balance(balance.getAmount().abs())
                        .currency(balance.getCurrency())
                        .direction(balance.getAmount().compareTo(BigDecimal.ZERO) > 0 ? "OWED_TO_ME" : "I_OWE")
                        .updatedAt(balance.getUpdatedAt())
                        .build())
                .toList();
    }

    @Transactional(readOnly = true)
    public FriendBalanceResponse getFriendBalance(String userId, String friendUserId) {
        return friendBalanceRepository.findByUserIdAndFriendUserId(userId, friendUserId)
                .map(balance -> FriendBalanceResponse.builder()
                        .friendUserId(balance.getFriendUserId())
                        .balance(balance.getAmount().abs())
                        .currency(balance.getCurrency())
                        .direction(balance.getAmount().compareTo(BigDecimal.ZERO) > 0 ? "OWED_TO_ME" : "I_OWE")
                        .updatedAt(balance.getUpdatedAt())
                        .build())
                .orElse(FriendBalanceResponse.builder()
                        .friendUserId(friendUserId)
                        .balance(BigDecimal.ZERO)
                        .currency("USD")
                        .direction("SETTLED")
                        .build());
    }

    @Transactional(readOnly = true)
    public GroupBalanceResponse getGroupBalance(String groupId, String currentUserId) {
        List<GroupDebt> debts = groupDebtRepository.findByGroupId(groupId).stream()
                .filter(debt -> debt.getAmount().compareTo(BigDecimal.ZERO) != 0)
                .toList();

        BigDecimal net = BigDecimal.ZERO;
        List<GroupBalanceEntryResponse> entries = new ArrayList<>();
        for (GroupDebt debt : debts) {
            entries.add(GroupBalanceEntryResponse.builder()
                    .debtorId(debt.getDebtorId())
                    .creditorId(debt.getCreditorId())
                    .amount(debt.getAmount())
                    .currency(debt.getCurrency())
                    .updatedAt(debt.getUpdatedAt())
                    .build());
            if (debt.getCreditorId().equals(currentUserId)) {
                net = net.add(debt.getAmount());
            }
            if (debt.getDebtorId().equals(currentUserId)) {
                net = net.subtract(debt.getAmount());
            }
        }

        String currency = debts.isEmpty() ? "USD" : debts.getFirst().getCurrency();
        return GroupBalanceResponse.builder()
                .groupId(groupId)
                .currency(currency)
                .netBalanceForCurrentUser(net)
                .debts(entries)
                .build();
    }

    /**
     * Applies confirmed settlement payments by reversing the equivalent expense debt effects.
     *
     * @param groupId group identifier
     * @param request settlement payments to apply
     */
    @Transactional
    public void applySettlement(String groupId, ApplySettlementRequest request) {
        for (SettlementPaymentEntry payment : request.getPayments()) {
            BigDecimal amount = scale(payment.getAmount());
            adjustGroupDebt(groupId, payment.getPayerId(), payment.getReceiverId(), amount.negate(), request.getCurrency());
            adjustFriendBalance(payment.getPayerId(), payment.getReceiverId(), amount, request.getCurrency());
            adjustFriendBalance(payment.getReceiverId(), payment.getPayerId(), amount.negate(), request.getCurrency());
            adjustPersonalBalance(payment.getPayerId(), amount.negate(), true, request.getCurrency());
            adjustPersonalBalance(payment.getReceiverId(), amount.negate(), false, request.getCurrency());
        }
    }

    private void adjustGroupDebt(
            String groupId, String debtorId, String creditorId, BigDecimal delta, String currency) {
        GroupDebt debt = groupDebtRepository
                .findByGroupIdAndDebtorIdAndCreditorId(groupId, debtorId, creditorId)
                .orElseGet(() -> GroupDebt.builder()
                        .groupId(groupId)
                        .debtorId(debtorId)
                        .creditorId(creditorId)
                        .amount(BigDecimal.ZERO)
                        .currency(currency)
                        .build());
        debt.setAmount(scale(debt.getAmount().add(delta)));
        if (debt.getAmount().compareTo(BigDecimal.ZERO) == 0) {
            if (debt.getId() != null) {
                groupDebtRepository.delete(debt);
            }
            return;
        }
        groupDebtRepository.save(debt);
    }

    private void adjustFriendBalance(String userId, String friendUserId, BigDecimal delta, String currency) {
        FriendBalance balance = friendBalanceRepository
                .findByUserIdAndFriendUserId(userId, friendUserId)
                .orElseGet(() -> FriendBalance.builder()
                        .userId(userId)
                        .friendUserId(friendUserId)
                        .amount(BigDecimal.ZERO)
                        .currency(currency)
                        .build());
        balance.setAmount(scale(balance.getAmount().add(delta)));
        if (balance.getAmount().compareTo(BigDecimal.ZERO) == 0) {
            if (balance.getId() != null) {
                friendBalanceRepository.delete(balance);
            }
            return;
        }
        friendBalanceRepository.save(balance);
    }

    private void adjustPersonalBalance(String userId, BigDecimal amount, boolean increaseOwe, String currency) {
        PersonalBalance balance = personalBalanceRepository.findById(userId)
                .orElseGet(() -> PersonalBalance.builder()
                        .userId(userId)
                        .totalOwedToMe(BigDecimal.ZERO)
                        .totalIOwe(BigDecimal.ZERO)
                        .currency(currency)
                        .build());
        if (increaseOwe) {
            balance.setTotalIOwe(scale(balance.getTotalIOwe().add(amount)));
        } else {
            balance.setTotalOwedToMe(scale(balance.getTotalOwedToMe().add(amount)));
        }
        personalBalanceRepository.save(balance);
    }

    private BigDecimal scale(BigDecimal value) {
        return value.setScale(SCALE, ROUNDING);
    }
}
