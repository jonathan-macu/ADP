USE [TMSEPRD]
GO

SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



-- =============================================
-- Author:		Jonathan Bruner
-- Create date: 10/09/2025
-- Description:	Function to check if a Person exists in NameEntity for the ADP Integration
--
-- A person matches if:
-- 1. Their SSN exists in BIOGRAPHY_MASTER
--
-- 2. Their FIRST_NAME and 2 other data points match in our system. (i.e. FIRST_NAME, LAST_NAME, and BIRTH_DTE all match)
--
-- INPUT:
--			@SSN int,
--			@FirstName varchar(30),
--			@MiddleName varchar(30),
--			@LastName varchar(30),
--			@Address varchar(150),
--			@BirthDte datetime,
--			@Phone varchar(30),
--			@Email varchar(50)
--
-- OUTPUT:
--			@ID_NUM INT
--
-------------------------------------------------------
--Modification History:
--DATE:		WHO:		WHAT:
-------------------------------------------------------

-- =============================================


CREATE FUNCTION [macu].[HR_CheckPerson_fn] 
(
	@SSN int NULL = NULL,
	@FirstName varchar(30) NULL = NULL,
	@MiddleName varchar(30) NULL = NULL,
	@LastName varchar(30) NULL = NULL,
	@Address varchar(150) NULL = NULL,
	@BirthDte datetime NULL = NULL,
	@Phone varchar(30) NULL = NULL,
	@Email varchar(50) NULL = NULL
)
RETURNS int
AS
BEGIN 

	DECLARE @ID_NUM int = NULL;

	SELECT 
		@ID_NUM = nm.ID_NUM
	FROM
		NameMaster nm
		LEFT JOIN NameAddressMaster nam
			ON nm.APPID = nam.NameMasterAppID
		LEFT JOIN AddressMaster am
			ON nam.AddressMasterAppID = am.AppID
		LEFT JOIN AlternateContactMethod acm
			ON nm.ID_NUM = acm.ID_NUM
		LEFT JOIN BIOGRAPH_MASTER bm
			ON nm.ID_NUM = bm.ID_NUM
		LEFT JOIN NamePhoneMaster npm
			ON nm.APPID = npm.NameMasterAppID
		LEFT JOIN PhoneMaster pm
			ON npm.PhoneMasterAppID = pm.AppID
	WHERE
		(	-- DIRECT SSN MATCH = AUTOMATIC MATCH
			bm.SSN = @SSN
		)
		OR
		(	-- FIRST NAME MUST MATCH AND AT LEAST 2 OTHER FIELDS MUST MATCH
			nm.FIRST_NAME = @FirstName
			AND
			(
				CASE WHEN nm.MIDDLE_NAME = @MiddleName THEN 1 ELSE 0 END +
				CASE WHEN nm.LAST_NAME = @LastName THEN 1 ELSE 0 END +
				CASE WHEN am.ADDR_LINE_1 = @Address THEN 1 ELSE 0 END +
				CASE WHEN bm.BIRTH_DTE = @BirthDte THEN 1 ELSE 0 END +
				CASE WHEN acm.AlternateContact = @Email THEN 1 ELSE 0 END +
				CASE WHEN pm.PHONE = @Phone THEN 1 ELSE 0 END
			) >= 2
		);

	RETURN @ID_NUM;
	
END;

GO


