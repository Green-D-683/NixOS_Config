{
    inputs,
    lib,
    self,
}:
lib.importDirRec ./. {inherit inputs self lib;}
