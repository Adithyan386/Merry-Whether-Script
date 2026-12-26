function MW.item(id,n)
 local inv=Config.Inventory=='auto' and 'ox_inventory' or Config.Inventory
 if not MW.up(inv) or not exports[inv]:CanCarryItem(id,Config.BlackItem,n) then return false end
 return exports[inv]:AddItem(id,Config.BlackItem,n)
end
