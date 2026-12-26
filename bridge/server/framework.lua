local M=MW
function M.up(name) return GetResourceState(name)=='started' end
function M.core()
 local q=Config.Framework
 if q=='qbox' or q=='qbx' then q='qbx_core' elseif q=='qb' or q=='qbcore' then q='qb-core' end
 if q=='auto' then q=M.up('qbx_core') and 'qbx_core' or 'qb-core' end
 if M.up(q) then return q end
end
function M.player(id)
 local q=M.core()
 if q=='qbx_core' then return exports.qbx_core:GetPlayer(id) end
 if q=='qb-core' then return exports['qb-core']:GetCoreObject().Functions.GetPlayer(id) end
end
function M.same(p)
 local obj=not p.gone and M.player(p.id)
 return obj and obj.PlayerData.citizenid==p.cid
end
function M.pay(p,amount,ref)
 if not M.same(p) then return false end
 local kind=Config.Rewards.MoneyType
 if kind=='black_money' then return M.item(p.id,amount) end
 if M.core()=='qbx_core' then return exports.qbx_core:AddMoney(p.id,kind,amount,ref) end
 return M.player(p.id).Functions.AddMoney(kind,amount,ref)
end
