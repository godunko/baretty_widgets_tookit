--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Internal subprograms for handling widget geometry. They are expected to be
--  used by containers and shells to update widget bounds.

pragma Restrictions (No_Elaboration_Code);

with uTUI.Rectangles;

package uTUI.Widgets.Internals
  with Pure
is

   procedure Set_Bounds
     (Widget : in out uTUI.Widgets.Widget'Class;
      Bounds : uTUI.Rectangles.Rectangle)
   with Inline;

end uTUI.Widgets.Internals;