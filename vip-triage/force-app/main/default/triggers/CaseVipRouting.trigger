trigger CaseVipRouting on Case (before insert) {
    VipCaseRouter.route(Trigger.new);
}
