USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/09/2025
-- Description:	Function to check if a Position exists in ORG_POS_MAST for the ADP Integration
--
-- A Position matches if:
-- 1. Position matches Position Title
-- 2. Position matches Position Desc
-- 3. Position fuzzy matches Position Title
-- 4. Position fuzzy matches Position Desc
--
-- INPUT:
--			@Position varchar(50)
--
-- OUTPUT:
--			@ORG_POS varchar(10)
--
-------------------------------------------------------
--Modification History:
--DATE:		WHO:		WHAT:
-------------------------------------------------------

-- =============================================

CREATE FUNCTION [macu].[HR_CheckPosition_fn] 
(
	@Position varchar(50)
)
RETURNS varchar(10)
AS
BEGIN 

	DECLARE @ORG_POS varchar(10) = NULL;

	SELECT 
		@ORG_POS = ORG_POS
	FROM
		ORG_POS_MAST
	WHERE
		(	-- ADP Position matches Position Title
			POS_TITLE = @Position
		)
		OR
		(	-- ADP Position matches Position Desc
			ORG_POS_DESC = @Position
		)
		/*
		OR
		(	-- FUZZY MATCH with Position Title
			POS_TITLE like '%' + @Position + '%'
		)
		OR
		(	-- FUZZY MATCH with Position Desc
			ORG_POS_DESC like '%' + @Position + '%'
		);
		*/

	RETURN @ORG_POS;
	
END;

GO