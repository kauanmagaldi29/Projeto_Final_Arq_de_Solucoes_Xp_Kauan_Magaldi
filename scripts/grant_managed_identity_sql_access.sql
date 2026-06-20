-- Script: grant_managed_identity_sql_access.sql
-- Objetivo: Conceder à Managed Identity da VMSS as permissões de leitura e escrita (db_datareader / db_datawriter) no banco VendasDB.

-- 1. Cria o usuário do banco de dados a partir da identidade gerenciada
CREATE USER [vmss-ecommerce-prod] FROM EXTERNAL PROVIDER;
GO

-- 2. Concede permissão de leitura
ALTER ROLE db_datareader ADD MEMBER [vmss-ecommerce-prod];
GO

-- 3. Concede permissão de escrita
ALTER ROLE db_datawriter ADD MEMBER [vmss-ecommerce-prod];
GO

-- 4. Verifica as permissões concedidas
SELECT
    dp.name        AS principal_name,
    dp.type_desc    AS principal_type,
    r.name          AS role_name
FROM sys.database_role_members drm
JOIN sys.database_principals dp ON drm.member_principal_id = dp.principal_id
JOIN sys.database_principals r  ON drm.role_principal_id   = r.principal_id
WHERE dp.name = 'vmss-ecommerce-prod';
GO
