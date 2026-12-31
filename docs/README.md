# server-ops

[English](README.md) | [日本語](README.ja.md)

## About this repository

A repository for things used to operate servers.

Scripts, configuration, procedures, and other operational material are organized by purpose.

## Goals

- **Make operations reproducible**: keep manual setup and registration work as scripts and documented procedures
- **Keep operational material in one place**: avoid scattering it across servers so the same material can be reused

## Out of scope

- Credential management (tokens and similar secrets are not stored in this repository)

## Documentation

| Document | Contents |
| --- | --- |
| [Registering the server status notification systemd services](ops/server-status-notification-systemd-install.md) | Procedure for registering and verifying the systemd services |
