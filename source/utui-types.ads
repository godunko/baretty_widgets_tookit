--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Types for widget and container access pointers to break circular
--  dependencies between packages.

--  pragma Restrictions (No_Elaboration_Code);

limited with uTUI.Widgets.Containers;
limited with uTUI.Widgets.Shells;

package uTUI.Types
  with Pure
is

   type Widget_Access is access all uTUI.Widgets.Widget'Class
   with Storage_Size => 0;

   type Container_Access is access all uTUI.Widgets.Containers.Container'Class
   with Storage_Size => 0;

   type Shell_Access is access all uTUI.Widgets.Shells.Shell'Class
   with Storage_Size => 0;

end uTUI.Types;