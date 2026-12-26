--!strict
-- Positive acceptance: exact Web 2.61.0 payload and current Editor reference agree.
-- The 1.2.2 negative boundary was justified by its older opaque Editor reference;
-- its historical changelog remains intact, but that restriction is superseded.
local context: ListenerContext = nil :: any
local reported = context:asReportedEvent()
if reported then
    local delay: number = reported.delaySeconds
    local legacy: ReportedEventInvocation = reported
    print(delay, legacy.delaySeconds)
end
