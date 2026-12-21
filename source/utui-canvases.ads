--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Interface for drawing operations

with uTUI.Cell_Buffers;
with uTUI.Rectangles;
with uTUI.Styles;

package uTUI.Canvases
  with Pure  --  , No_Elaboration_Code_All
is

   type Canvas (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer)
     is tagged limited private;

   not overriding procedure Fill
     (Self  : in out Canvas;
      Area  : uTUI.Rectangles.Rectangle;
      Style : uTUI.Styles.Style);

private

   type Canvas (Buffer : not null access uTUI.Cell_Buffers.Static_Cell_Buffer)
     is tagged limited null record;

end uTUI.Canvases;