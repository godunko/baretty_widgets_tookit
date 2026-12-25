--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

--  Private type that provides rendering capabilities for views.

with uTUI.Canvases;
with uTUI.Implementation.Views_Aggregation;
with uTUI.Rectangles;

package uTUI.Implementation.Views_Rendering
  with Pure
is

   type View_Renderable is abstract limited
     new uTUI.Implementation.Views_Aggregation.View_Aggregation with private;

   not overriding procedure Draw
     (Self   : in out View_Renderable;
      Canvas : in out uTUI.Canvases.Canvas'Class) is abstract;

   procedure Invalidate
     (Self : in out View_Renderable'Class;
      Area : uTUI.Rectangles.Rectangle);
   --  Invalidate the specified area of the view.

private

   type View_Renderable is abstract limited
     new uTUI.Implementation.Views_Aggregation.View_Aggregation
   with null record;

end uTUI.Implementation.Views_Rendering;