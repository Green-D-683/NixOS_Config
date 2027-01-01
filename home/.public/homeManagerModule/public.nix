# Import this module to copy my home-manager configuration, this will disable SOPS and all related services, preventing failure due to lacking the decryption key.
{lib, ...}: {
    enableSops = lib.mkForce false;
}
