--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Root type for all containers widgets

package uTUI.Widgets.Containers
  with Pure
is

   type Container is abstract limited new Widget with private;

private

   type Container is abstract limited new Widget with null record;

end uTUI.Widgets.Containers;