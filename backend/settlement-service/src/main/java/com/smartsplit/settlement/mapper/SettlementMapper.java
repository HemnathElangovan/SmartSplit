package com.smartsplit.settlement.mapper;

import com.smartsplit.settlement.client.dto.GroupBalanceClientResponse;
import com.smartsplit.settlement.client.dto.GroupBalanceEntryClientResponse;
import com.smartsplit.settlement.dto.response.OutstandingBalanceResponse;
import com.smartsplit.settlement.dto.response.SettlementHistoryResponse;
import com.smartsplit.settlement.dto.response.SettlementResponse;
import com.smartsplit.settlement.dto.response.SettlementSummaryResponse;
import com.smartsplit.settlement.dto.response.SettlementTransactionResponse;
import com.smartsplit.settlement.entity.Settlement;
import com.smartsplit.settlement.entity.SettlementHistory;
import com.smartsplit.settlement.entity.SettlementTransaction;
import com.smartsplit.settlement.service.strategy.SettlementInstruction;
import com.smartsplit.settlement.util.BalanceLedger;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;

import java.util.List;

/**
 * MapStruct mapper for settlement entities and DTOs.
 */
@Mapper(componentModel = "spring")
public interface SettlementMapper {

    SettlementResponse toResponse(Settlement settlement);

    SettlementSummaryResponse toSummary(Settlement settlement);

    @Mapping(target = "transactionCount", expression = "java(settlement.getTransactions() == null ? 0 : settlement.getTransactions().size())")
    SettlementSummaryResponse toSummaryWithCount(Settlement settlement);

    SettlementTransactionResponse toTransactionResponse(SettlementTransaction transaction);

    List<SettlementTransactionResponse> toTransactionResponses(List<SettlementTransaction> transactions);

    SettlementHistoryResponse toHistoryResponse(SettlementHistory history);

    List<SettlementHistoryResponse> toHistoryResponses(List<SettlementHistory> histories);

    OutstandingBalanceResponse toOutstandingBalance(GroupBalanceEntryClientResponse entry);

    List<OutstandingBalanceResponse> toOutstandingBalances(List<GroupBalanceEntryClientResponse> entries);

    @Mapping(target = "debts", source = "debts")
    BalanceLedger toLedger(GroupBalanceClientResponse response);

    BalanceLedger.DebtEntry toDebtEntry(GroupBalanceEntryClientResponse entry);

    @Mapping(target = "id", ignore = true)
    @Mapping(target = "status", constant = "PENDING")
    @Mapping(target = "paymentMethod", ignore = true)
    @Mapping(target = "upiReference", ignore = true)
    @Mapping(target = "createdAt", ignore = true)
    @Mapping(target = "completedAt", ignore = true)
    @Mapping(target = "settlement", ignore = true)
    SettlementTransaction toTransactionEntity(SettlementInstruction instruction);

    List<SettlementTransaction> toTransactionEntities(List<SettlementInstruction> instructions);
}
