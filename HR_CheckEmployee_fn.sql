USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/09/2025
-- Description:	Function to check if an Employee exists in EMPL_MAST for the ADP Integration
--
-- A Employee matches if:
-- 1. ID_NUM exists in EMPL_MAST
--
-- INPUT:
--			@ID_NUM int
--
-- OUTPUT:
--			@Exists bit
--
-------------------------------------------------------
--Modification History:
--DATE:		WHO:		WHAT:
-------------------------------------------------------

-- =============================================

CREATE FUNCTION [macu].[HR_CheckEmployee_fn] 
(
	@ID_NUM int
)
RETURNS bit
AS
BEGIN 

	DECLARE @Exists bit = 0;

	IF EXISTS (SELECT 1 FROM EMPL_MAST WHERE ID_NUM = @ID_NUM)
		SET @Exists = 1;

	RETURN @Exists;
	
END;

GO