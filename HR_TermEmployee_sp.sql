USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/16/2025
-- Description:	Terminate Employee for the ADP Integration 
-------------------------------------------------------
--Modification History:
--DATE:			WHO:		WHAT:
-------------------------------------------------------
--
--=============================================
 
CREATE   PROCEDURE [macu].[HR_TermEmployee_sp] (@ID_NUM int, @TermDate datetime, @TermReason varchar(20))

AS

SET NOCOUNT ON;

--	Inactivate the Employee Record
IF @TermReason = 'Voluntary'
	BEGIN
	UPDATE 
		EMPL_MAST
	SET
		ACT_INACT_STS = 'I',
		TERMINATION_DTE = @TermDate,
		TERMINATION_REASON = 'OT'	-- Voluntary - Other
	WHERE
		ID_NUM = @ID_NUM
	END

IF @TermReason = 'Involuntary'
	BEGIN
	UPDATE 
		EMPL_MAST
	SET
		ACT_INACT_STS = 'I',
		TERMINATION_DTE = @TermDate,
		TERMINATION_REASON = 'IO'	-- Involuntary - Other
	WHERE
		ID_NUM = @ID_NUM
	END

--	Inactivate the Position History
UPDATE
	IND_POS_HIST
SET
	POS_STS = 'I',
	POS_END_DTE = @TermDate
WHERE
	ID_NUM = @ID_NUM
	and
	POS_STS = 'A'