# A machine I work on, locally or over SSH.
{ config, ... }:
{
  features.workstation.includes = with config.features; [
    fleet
    development
    github
    mosh-server
    t3code
    t3-fast-sync
  ];
}
