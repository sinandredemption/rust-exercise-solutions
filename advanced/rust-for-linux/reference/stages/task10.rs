// SPDX-License-Identifier: GPL-2.0
//! Rust-for-Linux lab.
use core::pin::Pin;
use kernel::{
    fs::File,
    miscdevice::{MiscDevice, MiscDeviceOptions, MiscDeviceRegistration},
    prelude::*,
    types::ForeignOwnable,
};
module! {
    type: Lab,
    name: "rfl_lab",
    description: "Rust misc device lab",
    license: "GPL",
}

#[pin_data(PinnedDrop)]
struct Lab {
    #[pin]
    _reg: MiscDeviceRegistration<Session>,
}
impl kernel::InPlaceModule for Lab {
    fn init(_: &'static ThisModule) -> impl PinInit<Self, Error> {
        let opts = MiscDeviceOptions { name: c"rfl-lab" };
        pr_info!("rfl_lab: register\n");
        try_pin_init!(Self { _reg <- MiscDeviceRegistration::register(opts) })
    }
}
#[pinned_drop]
impl PinnedDrop for Lab {
    fn drop(self: Pin<&mut Self>) { pr_info!("rfl_lab: dropping registration\n"); }
}

const HELLO: u32 = kernel::ioctl::_IO(b'|' as u32, 0x80);

#[pin_data]
struct Session { _marker: u8 }
#[vtable]
impl MiscDevice for Session {
    type Ptr = Pin<KBox<Self>>;
    fn open(_: &File, _: &MiscDeviceRegistration<Self>) -> Result<Self::Ptr> {
        let session = KBox::try_pin_init(try_pin_init!(Self { _marker: 0 }), GFP_KERNEL)?;
        pr_info!("rfl_lab: open\n");
        Ok(session)
    }

    fn ioctl(_: <Self::Ptr as ForeignOwnable>::Borrowed<'_>, _: &File, cmd: u32, _: usize) -> Result<isize> {
        match cmd {
            HELLO => { pr_info!("rfl_lab: hello\n"); Ok(0) }
            _ => Err(ENOTTY),
        }
    }
}
