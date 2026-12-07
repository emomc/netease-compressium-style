# -*- coding: utf-8 -*-

from mod.common.mod import Mod
import mod.server.extraServerApi as serverApi


@Mod.Binding(name="CompressiumInventoryBadge", version="1.0.9")
class CompressiumInventoryBadgeMod(object):

    @Mod.InitServer()
    def server_init(self):
        serverApi.RegisterSystem(
            "CompressiumInventoryBadge",
            "CompressiumInventoryBadgeServer",
            "compressiumScripts.server.CompressiumInventoryBadgeServerSystem"
        )

    @Mod.DestroyServer()
    def server_destroy(self):
        pass