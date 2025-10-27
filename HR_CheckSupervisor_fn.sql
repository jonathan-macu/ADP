USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/09/2025
-- Description:	Function to check if a Supervisor exists in SUPERVIS_MAST for the ADP Integration
--
-- A Position matches if:
-- 1. Supervisor_ID matches ID_NUM in SUPERVIS_MAST
--
-- INPUT:
--			@Super_ID int
--
-- OUTPUT:
--			@Exists bit
--
-------------------------------------------------------
--Modification History:
--DATE:		WHO:		WHAT:
-------------------------------------------------------

-- =============================================

CREATE FUNCTION [macu].[HR_CheckSupervisor_fn] 
(
	@Super_ID int
)
RETURNS bit
AS
BEGIN 

	DECLARE @Exists bit = 0;

	IF EXISTS (SELECT 1 FROM SUPERVIS_MAST WHERE ID_NUM = @Super_ID)
		SET @Exists = 1;

	RETURN @Exists;
	
END;

GO