--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  uTUI application entry points

with uTUI.Widgets;

package uTUI.Application is

   procedure Initialize;

   procedure Run;

   procedure Finalize;

   procedure Set_Root (Root : not null uTUI.Widgets.Widget_Access);

end uTUI.Application;
