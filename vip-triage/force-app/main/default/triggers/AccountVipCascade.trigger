trigger AccountVipCascade on Account (after insert, after update) {
    VipCascade.handle(Trigger.new, Trigger.oldMap);
}
