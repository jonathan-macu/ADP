USE [TMSEPRD]
GO

/****** Object:  StoredProcedure [dbo].[J1_InsertName]    Script Date: 9/29/2025 10:01:56 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO



--- J1_InsertName (Patch 3) 
CREATE   PROCEDURE [dbo].[J1_InsertName] (@ID_NUM int NULL = NULL, @LAST_NAME VARCHAR(60), @FIRST_NAME VARCHAR(30), @MIDDLE_NAME VARCHAR(30) NULL = NULL,
		@PREFIX CHAR(3) NULL = NULL, @JOINT_PREFIX CHAR(3) NULL = NULL, @SUFFIX CHAR(3) NULL = NULL, @TITLE CHAR(30) NULL = NULL,
		@NAME_FORMAT CHAR(1) NULL = NULL, @NAME_STS CHAR(1) NULL = NULL, @NAME_TYPE CHAR(1) NULL = NULL, @PARTY_TYPE CHAR(1) NULL = NULL,
		@BIRTH_NAME CHAR(30) NULL = NULL, @PREFERRED_NAME CHAR(30) NULL = NULL, @NICKNAME CHAR(15) NULL = NULL,
		@NAME_PRIVATE CHAR(1) NULL = 'N', @STOP_ALL_MAIL CHAR(1) NULL = 'N', @DTE_CONFIRMED DATETIME NULL = NULL, @UPDATE_SOURCE CHAR(1) NULL = NULL,
		@PRIMARY_RESPONSIBL CHAR(2) NULL = NULL, @SOUNDEX_CDE CHAR(8) NULL = NULL, @MSM_CURRENT_ADDR CHAR(1) NULL = 'N', @CURRENT_ADDRESS CHAR(4) NULL = NULL,
		@ADDR_CDE_WRK_FLD CHAR(4) NULL = NULL, @SHOW_ON_WEB CHAR(1) NULL = 'E', @IS_FERPA_RESTRICTED CHAR(1) NULL = 'N', @THIRD_PTY_BILL_TYPE_DEF_APPID INT NULL = NULL,
		@UDEF_1A_1 CHAR(1) NULL = NULL, @UDEF_1A_2 CHAR(1) NULL = NULL, @UDEF_1A_3 CHAR(1) NULL = NULL, @UDEF_1A_4 CHAR(1) NULL = NULL, @UDEF_1A_5 CHAR(1) NULL = NULL,
		@UDEF_2A_1 CHAR(2) NULL = NULL, @UDEF_2A_2 CHAR(2) NULL = NULL, @UDEF_2A_3 CHAR(2) NULL = NULL, @UDEF_3A_1 CHAR(3) NULL = NULL, @UDEF_3A_2 CHAR(3) NULL = NULL,
		@UDEF_3A_3 CHAR(3) NULL = NULL, @UDEF_5A_1 CHAR(5) NULL = NULL, @UDEF_5A_2 CHAR(5) NULL = NULL, @UDEF_10A_1 CHAR(10) NULL = NULL, @UDEF_11_2_N_1 NUMERIC(11,2) NULL = 0,
		@UDEF_ID_1 INT NULL = NULL, @UDEF_ID_2 INT NULL = NULL, @UDEF_DTE_1 DATETIME NULL = NULL, @UDEF_DTE_2 DATETIME NULL = NULL,
		@USER_NAME varchar(513) NULL = NULL, @JOB_NAME varchar(30) NULL = NULL, @JOB_TIME datetime NULL = NULL)
AS

/*-----------------------------------------------------------------------------------------------------------------------------------------------------------
--     File: DS_10942_J1_InsertName.sql
--     Author: MHPenrod
--     Initial Version: 2021
--     Initial User Story: 
--     Date: 05/05/2021
-------------------------------------------------------------------------------------------------------------------------------------------------------------
--     Change History
-- Date:				Author:		PBI/Version:		Description:
-------------------------------------------------------------------------------------------------------------------------------------------------------------  
-- 2022.14.09		JAChristophel	2022.2				Fix empty result set when party type is O 
-- 2025.02.20		TPrice			66653/2024.2		Add [dbo] to objects, and allow all values from TABLE_DETAIL for NAME_FORMAT.
-- 2025.05.28		TPrice			108343/2024.2.0.2	Fix issue where NAME_FORMAT fails for NULL values.
-- 2025.07.17		TPrice			109426/2024.2.0.3	Allow original hardcoded values for NAME_FORMAT as well as TABLE_DETAIL customs.
-------------------------------------------------------------------------------------------------------------------------------------------------------------*/ 
BEGIN
DECLARE @PROCEDURE_PART VARCHAR(255), @INITIAL_TRAN_COUNT INT, @new_id_num int;
SELECT @INITIAL_TRAN_COUNT = @@TRANCOUNT;
SET NOCOUNT ON;

BEGIN TRY
SET @PROCEDURE_PART = 'Initial Validations';
IF @ID_NUM IS NOT NULL
	BEGIN
	-- ID_NUM passed in as parameter.  Make sure it is not already used.
	IF EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @ID_NUM)
		BEGIN
		PRINT '@ID_NUM value already in use.  Cannot create Namemaster row with duplicate ID_NUM.';
		RETURN -1;
		END
	ELSE
		BEGIN
		SET @new_id_num = @ID_NUM;
		END
	END

IF @PREFIX IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].TD_PREFIX_VIEW WHERE VALUE = @PREFIX)
	BEGIN
	PRINT 'Invalid @PREFIX value.  NameMaster row not created.';
	RETURN -1;
	END

IF @JOINT_PREFIX IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].TD_JOINT_PREFIX_VIEW WHERE VALUE = @JOINT_PREFIX)
	BEGIN
	PRINT 'Invalid @JOINT_PREFIX value.  NameMaster row not created.';
	RETURN -1;
	END

IF @SUFFIX IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].TD_SUFFIX_VIEW WHERE VALUE = @SUFFIX)
	BEGIN
	PRINT 'Invalid @SUFFIX value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@NAME_FORMAT, 'I') NOT IN ('I', 'B') AND
	NOT EXISTS (SELECT 1 FROM [dbo].TABLE_DETAIL WHERE COLUMN_NAME='name_format' AND TABLE_VALUE=@NAME_FORMAT)
	BEGIN
	PRINT 'Invalid @NAME_FORMAT value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@PARTY_TYPE, 'P') NOT IN ('P', 'O')
	BEGIN
	PRINT 'Invalid @PARTY_TYPE value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@NAME_PRIVATE, 'N') NOT IN ('Y', 'N')
	BEGIN
	PRINT 'Invalid @NAME_PRIVATE value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@STOP_ALL_MAIL, 'N') NOT IN ('Y', 'N')
	BEGIN
	PRINT 'Invalid @STOP_ALL_MAIL value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@MSM_CURRENT_ADDR, 'N') NOT IN ('Y', 'N')
	BEGIN
	PRINT 'Invalid @MSM_CURRENT_ADDR value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@SHOW_ON_WEB, 'E') NOT IN ('E', ' ', 'N')
	BEGIN
	PRINT 'Invalid @SHOW_ON_WEB value.  NameMaster row not created.';
	RETURN -1;
	END

IF ISNULL(@IS_FERPA_RESTRICTED, 'N') NOT IN ('Y', 'N')
	BEGIN
	PRINT 'Invalid @IS_FERPA_RESTRICTED value.  NameMaster row not created.';
	RETURN -1;
	END

IF @THIRD_PTY_BILL_TYPE_DEF_APPID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM [dbo].THIRD_PTY_BILL_TYPE_DEF WHERE APPID = @THIRD_PTY_BILL_TYPE_DEF_APPID)
	BEGIN
	PRINT 'Invalid @THIRD_PTY_BILL_TYPE_DEF_APPID value.  NameMaster row not created.';
	RETURN -1;
	END

BEGIN TRAN;
SET @PROCEDURE_PART = 'Get required values';
-- Generate new ID_NUM value and validate that it is not already in use.  If found, generate another.
IF @ID_NUM IS NULL
	BEGIN
	-- @ID_NUM was not passed in, so generate a new ID_NUM.
	SELECT @new_id_num = NEXT VALUE FOR [dbo].JEXSNK_NAME_MASTER_SEQ;
	IF EXISTS (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @new_id_num)
		BEGIN
		-- New ID_NUM value is already used.  Get another and try again.
		WHILE (SELECT 1 FROM [dbo].NameMaster WHERE ID_NUM = @new_id_num) = 1
			BEGIN
			SELECT @new_id_num = NEXT VALUE FOR [dbo].JEXSNK_NAME_MASTER_SEQ;
			END
		END
	END

SET @PROCEDURE_PART = 'Insert NameMaster row';
INSERT INTO [dbo].NameMaster (ID_NUM, LAST_NAME, FIRST_NAME, MIDDLE_NAME, PREFIX, JOINT_PREFIX, SUFFIX, TITLE,
	NAME_FORMAT, NAME_STS, NAME_TYPE, PARTY_TYPE, BIRTH_NAME, PREFERRED_NAME, NICKNAME, 
	NAME_PRIVATE, STOP_ALL_MAIL, DTE_CONFIRMED, UPDATE_SOURCE, PRIMARY_RESPONSIBL, SOUNDEX_CDE,
	MSM_CURRENT_ADDR, CURRENT_ADDRESS, ADDR_CDE_WRK_FLD, SHOW_ON_WEB, IS_FERPA_RESTRICTED, THIRD_PTY_BILL_TYPE_DEF_APPID,
	UDEF_1A_1, UDEF_1A_2, UDEF_1A_3, UDEF_1A_4, UDEF_1A_5, UDEF_2A_1, UDEF_2A_2, UDEF_2A_3, UDEF_3A_1, UDEF_3A_2, UDEF_3A_3,
	UDEF_5A_1, UDEF_5A_2, UDEF_10A_1, UDEF_11_2_N_1, UDEF_ID_1, UDEF_ID_2, UDEF_DTE_1, UDEF_DTE_2,
	USER_NAME, JOB_NAME, JOB_TIME)
	VALUES (@new_id_num, @LAST_NAME, @FIRST_NAME, @MIDDLE_NAME, @PREFIX, @JOINT_PREFIX, @SUFFIX, @TITLE,
	@NAME_FORMAT, @NAME_STS, @NAME_TYPE, ISNULL(@PARTY_TYPE, 'P'), @BIRTH_NAME, @PREFERRED_NAME, @NICKNAME, 
	ISNULL(@NAME_PRIVATE, 'N'), ISNULL(@STOP_ALL_MAIL, 'N'), @DTE_CONFIRMED, @UPDATE_SOURCE, @PRIMARY_RESPONSIBL, @SOUNDEX_CDE,
	ISNULL(@MSM_CURRENT_ADDR, 'N'), @CURRENT_ADDRESS, @ADDR_CDE_WRK_FLD, ISNULL(@SHOW_ON_WEB, 'E'), ISNULL(@IS_FERPA_RESTRICTED, 'N'), @THIRD_PTY_BILL_TYPE_DEF_APPID,
	@UDEF_1A_1, @UDEF_1A_2, @UDEF_1A_3, @UDEF_1A_4, @UDEF_1A_5, @UDEF_2A_1, @UDEF_2A_2, @UDEF_2A_3, @UDEF_3A_1, @UDEF_3A_2, @UDEF_3A_3,
	@UDEF_5A_1, @UDEF_5A_2, @UDEF_10A_1, ISNULL(@UDEF_11_2_N_1, 0), @UDEF_ID_1, @UDEF_ID_2, @UDEF_DTE_1, @UDEF_DTE_2,
	@USER_NAME, @JOB_NAME, @JOB_TIME);

SELECT nm.APPID [NameMaster_APPID], nm.ID_NUM, nm.LAST_NAME, nm.FIRST_NAME, nm.MIDDLE_NAME, p.AppID [Party_AppID], p.GOID [Party_GOID]
  FROM [dbo].NameMaster nm
  LEFT JOIN [dbo].Person per ON nm.APPID = per.NameMasterAppID
  LEFT JOIN [dbo].Organization org ON nm.APPID = org.NameMasterAppID
  JOIN [dbo].Party p ON per.AppID = p.AppID OR org.AppID = p.AppID
 WHERE nm.ID_NUM = @new_id_num;

SET NOCOUNT OFF;
COMMIT TRAN;
RETURN @new_id_num;
END TRY

BEGIN CATCH
	IF @@TRANCOUNT > @INITIAL_TRAN_COUNT  ROLLBACK TRANSACTION;
	DECLARE @sev int, @PROCNAME sysname, @DBNAME sysname, @ERRNO INT, @ERRMSG VARCHAR(300);
	DECLARE @ERROR_SEVERITY_NO varchar(10), @ERROR_LINE_NO INT, @ERROR_STATE_NO INT;
	SET @ERRNO = Error_Number();
	SET @PROCNAME = OBJECT_NAME(@@PROCID);
	SET @DBNAME = DB_NAME();
	SET @ERROR_SEVERITY_NO = Error_Severity();
	SET @ERROR_LINE_NO = Error_Line();
	SET @ERROR_STATE_NO = Error_State();
	SET @sev = Error_Severity();
	DECLARE @cr char(2) = CHAR(13) + CHAR(10);
	IF @ERRMSG IS NOT NULL
		BEGIN
		SELECT @ERRMSG = @ERRMSG + @cr + 'Error(' + ISNULL(Cast(Error_Number() AS varchar(10)),'Undefined') + '): ' + ISNULL(Error_Message(),'Undefined error message') + @cr
			+ ' Severity: ' + IsNull(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
			+ ' State:    ' + IsNull(Cast(Error_State() as varchar(10)),'UNK') + @cr
			+ ' Procedure: ' + IsNull(Error_Procedure(),'None.') + @cr
			+' Line #:    ' + IsNull(Cast(Error_Line() as varchar(10)),'UNK');
		END
	ELSE       
		BEGIN
		SELECT @ERRMSG = 'Error(' + ISNULL(Cast(Error_Number() AS varchar(10)),'Undefined') + '): ' + ISNULL(Error_Message(),'Undefined error message') + @cr
			+ ' Severity: ' + IsNull(Cast(Error_Severity()as varchar(10)),'UNK') + @cr
			+ ' State:    ' + IsNull(Cast(Error_State() as varchar(10)),'UNK') + @cr
			+ ' Procedure: ' + IsNull(Error_Procedure(),'None.') + @cr
			+' Line #:    ' + IsNull(Cast(Error_Line() as varchar(10)),'UNK');
		END
	RAISERROR( @errmsg, @sev, 2 );
	EXECUTE ERROR_LOG$CATCH @PROCNAME, @PROCEDURE_PART, @ERRNO, @ERRMSG, @DBNAME, @ERROR_SEVERITY_NO, @ERROR_LINE_NO, @ERROR_STATE_NO;
	RETURN -1;
END CATCH;
END
GO

