# -*- coding: utf-8 -*-

import mod.server.extraServerApi as serverApi


ServerSystem = serverApi.GetServerSystemCls()
NAMESPACE = "wmcmcemogdkchjysb"
BADGE_BY_TIER = dict((tier, NAMESPACE + ":compressium_badge_" + str(tier)) for tier in range(1, 10))
ITEM_PREFIX = NAMESPACE + ":compressium_"


class CompressiumInventoryBadgeServerSystem(ServerSystem):

    def __init__(self, namespace, system_name):
        ServerSystem.__init__(self, namespace, system_name)
        self._level_id = serverApi.GetLevelId()
        self._item_factory = serverApi.GetEngineCompFactory()
        self._game = self._item_factory.CreateGame(self._level_id)
        self._refreshing = set()
        engine_namespace = serverApi.GetEngineNamespace()
        engine_system = serverApi.GetEngineSystemName()
        self.ListenForEvent(
            engine_namespace, engine_system,
            "PlayerInventoryOpenScriptServerEvent", self,
            self._on_inventory_open
        )
        self.ListenForEvent(
            engine_namespace, engine_system,
            "InventoryItemChangedServerEvent", self,
            self._on_inventory_changed
        )

    def Destroy(self):
        self.UnListenAllEvents()

    def _on_inventory_open(self, args):
        player_id = args.get("playerId")
        if player_id:
            self._game.AddTimer(0.05, self._refresh_player_inventory, player_id)

    def _on_inventory_changed(self, args):
        player_id = args.get("playerId")
        if not player_id:
            return
        self._game.AddTimer(0.05, self._refresh_player_inventory, player_id)

    def _refresh_player_inventory(self, player_id):
        if player_id in self._refreshing:
            return
        self._refreshing.add(player_id)
        try:
            item_component = self._item_factory.CreateItem(player_id)
            item_pos = serverApi.GetMinecraftEnum().ItemPosType
            items = {}
            for slot in range(36):
                item = item_component.GetPlayerItem(item_pos.INVENTORY, slot, True)
                if item:
                    updated = self._with_badge(item, item_component)
                    if updated is not None:
                        items[(item_pos.INVENTORY, slot)] = updated
            if items:
                item_component.SetPlayerAllItems(items)
        finally:
            self._refreshing.discard(player_id)

    def _with_badge(self, item, item_component):
        item_name = item.get("itemName", "")
        if not item_name.startswith(ITEM_PREFIX):
            return None
        try:
            tier = int(item_name.rsplit("_", 1)[1])
        except (TypeError, ValueError):
            return None
        if tier not in BADGE_BY_TIER:
            return None
        badge = BADGE_BY_TIER[tier]
        if item_component.GetItemLayer(item, 1) == badge:
            return None
        if item_component.SetItemLayer(item, 1, badge):
            return item
        return None