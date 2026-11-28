
CREATE PROCEDURE [dbo].[usp_benefits_get_by_id]
    @Id UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;

    -- 1. Dados principais do benefício
    SELECT TOP (1)
        b.id AS Id,
        b.partner_id AS PartnerId,
        p.trade_name AS PartnerName,
        b.title AS Title,
        b.benefit_type AS BenefitType,
        b.direction AS Direction,
        b.status AS Status,
        b.target_actor_type AS TargetActorType,
        b.short_description AS ShortDescription,
        b.full_description AS FullDescription,
        b.internal_notes AS InternalNotes,
        b.eligibility_type AS EligibilityType,
        CASE
            WHEN b.eligibility_type = 'open'
                THEN 'Elegibilidade aberta'
            WHEN b.eligibility_type = 'level'
                THEN 'Elegibilidade por nível'
            WHEN b.eligibility_type = 'behavior'
                THEN 'Elegibilidade por comportamento'
            WHEN b.eligibility_type = 'code'
                THEN 'Elegibilidade por código'
            WHEN b.eligibility_type = 'hybrid'
                THEN 'Elegibilidade híbrida'
            ELSE b.eligibility_type
        END AS EligibilitySummary,
        b.usage_scope AS UsageScope,
        b.recurrence_type AS RecurrenceType,
        b.recurrence_value AS RecurrenceLimit,
        b.recurrence_period AS RecurrencePeriod,
        b.starts_at AS ValidFrom,
        b.ends_at AS ValidUntil,
        b.auto_activate_when_approved AS AutoActivateWhenApproved,
        b.requires_manual_release AS RequiresManualRelease,
        b.highlight_in_showcase AS HighlightInShowcase,
        b.stacking_rule AS StackingRule,
        b.created_at AS CreatedAt,
        b.updated_at AS UpdatedAt
    FROM dbo.benefits b
    LEFT JOIN dbo.partners p
        ON p.id = b.partner_id
    WHERE b.id = @Id;

    -- 2. Níveis de elegibilidade
    SELECT
        level_type AS LevelType,
        level_code AS LevelCode
    FROM dbo.benefit_level_scopes
    WHERE benefit_id = @Id
    ORDER BY created_at DESC;

    -- 3. Regras comportamentais
    SELECT TOP (1)
        min_frequency_enabled AS MinFrequencyEnabled,
        min_frequency_value AS MinFrequencyValue,
        frequency_window_months AS FrequencyWindowMonths,
        min_ticket_enabled AS MinTicketEnabled,
        min_ticket_value AS MinTicketValue,
        ticket_window_months AS TicketWindowMonths,
        first_use_only AS FirstUseOnly,
        requires_matilha_approval AS RequiresMatilhaApproval,
        custom_rule_text AS CustomRuleText
    FROM dbo.benefit_behavior_rules
    WHERE benefit_id = @Id
    ORDER BY created_at DESC;

    -- 4. Regras de código de acesso
    SELECT TOP (1)
        requires_access_code AS RequiresAccessCode,
        allow_any_active_partner_code AS AllowAnyActivePartnerCode,
        specific_access_code_id AS SpecificAccessCodeId,
        code_validation_mode AS CodeValidationMode
    FROM dbo.benefit_code_rules
    WHERE benefit_id = @Id
    ORDER BY created_at DESC;

    -- 5. Última solicitação de ajuste
    SELECT TOP (1)
        r.review_status AS ReviewStatus,
        r.review_point AS ReviewPoint,
        r.review_recommendation AS ReviewRecommendation,
        r.reviewed_at AS ReviewedAt,
        r.reviewed_by_user_id AS ReviewedByUserId
    FROM dbo.benefit_reviews r
    WHERE r.benefit_id = @Id
      AND r.review_status = 'changes_requested'
    ORDER BY
        r.reviewed_at DESC,
        r.id DESC;
END
GO
