// SPDX-License-Identifier: GPL-2.0
/* A kernel module quest. Load it only inside a lab VM, never on your host. */
#define pr_fmt(fmt) KBUILD_MODNAME ": " fmt

#include <linux/init.h>
#include <linux/module.h>

static int __init quest_init(void)
{
	pr_info("loaded\n");
	return 0;
}

static void __exit quest_exit(void)
{
	pr_info("unloaded\n");
}

module_init(quest_init);
module_exit(quest_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Linux roadmap quest module");
