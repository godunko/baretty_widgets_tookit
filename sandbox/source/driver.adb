--
--  Copyright (C) 2026, Vadim Godunko <vgodunko@gmail.com>
--
--  SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
--

pragma Ada_2022;

with uTUI.Application;

procedure Driver is
begin
   uTUI.Application.Initialize;

   begin
      uTUI.Application.Run;

   exception
      when others =>
         uTUI.Application.Finalize;

         raise;
   end;

   uTUI.Application.Finalize;
end Driver;
