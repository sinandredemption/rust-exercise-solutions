// SPDX-License-Identifier: GPL-2.0
//! Rust-for-Linux lab.
use kernel::prelude::*;
module! {
    type: Lab,
    name: "rfl_lab",
    description: "Rust misc device lab",
    license: "GPL",
}

struct Lab;
impl kernel::Module for Lab {
    fn init(_: &'static ThisModule) -> Result<Self> {
        pr_info!("rfl_lab: smoke init\n");
        Ok(Self)
    }
}
impl Drop for Lab {
    fn drop(&mut self) { pr_info!("rfl_lab: smoke exit\n"); }
}
