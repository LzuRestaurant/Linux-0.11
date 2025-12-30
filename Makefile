#
# Linux 0.11 Makefile
#

# 操作系统名称
OS = Linux

# 指定硬件镜像文件
HDA_IMG = hdc-0.11.img

# 指定 calltree 工具路径
CALLTREE=$(shell find tools/ -name "calltree" -perm 755 -type f)

# 如果需要 RAM 磁盘设备，定义块大小
#RAMDISK = -DRAMDISK=512
RAMDISK =

# 包含通用配置
include Makefile.header

# 链接器标志
# LDFLAGS	+= -Ttext 0 -e startup_32
# LDFLAGS	+= -Ttext 0x80200000 -e _start
LDFLAGS	+= -T linker.ld

# 编译器标志
CFLAGS	+= $(RAMDISK) -Iinclude
CPP	+= -Iinclude

#
# ROOT_DEV 指定制作镜像时的默认根设备。
# 可以是 FLOPPY, /dev/xxxx 或者为空，为空时 'build' 工具会使用默认值 /dev/hd6。
#
ROOT_DEV= #FLOPPY

# 归档文件和库
ARCHIVES=kernel/kernel.o mm/mm.o fs/fs.o
DRIVERS =kernel/blk_drv/blk_drv.a kernel/chr_drv/chr_drv.a
MATH	=kernel/math/math.a
LIBS	=lib/lib.a

# 隐式规则
.c.s:
	@$(CC) $(CFLAGS) -S -o $*.s $<
.s.o:
	@$(AS)  -o $*.o $<
.c.o:
	@$(CC) $(CFLAGS) -c -o $*.o $<

# 默认目标
all:	Image

# 生成 Image 镜像文件
Image: tools/system
	@cp -f tools/system system.tmp
	@$(STRIP) system.tmp
	@$(OBJCOPY) -O binary -R .note -R .comment system.tmp Image
	@rm system.tmp
	@sync

# Image: boot/bootsect boot/setup tools/system
# 	@cp -f tools/system system.tmp
# 	@$(STRIP) system.tmp
# 	@$(OBJCOPY) -O binary -R .note -R .comment system.tmp tools/kernel
# 	@tools/build.sh boot/bootsect boot/setup tools/kernel Image $(ROOT_DEV)
# 	@rm system.tmp
# 	@rm -f tools/kernel
# 	@sync

# 制作启动软盘
disk: Image
	@dd bs=8192 if=Image of=/dev/fd0

# 编译 boot/head.o
boot/head.o: boot/head.s
	@$(MAKE) head.o -C boot/

# 链接生成 tools/system
tools/system:	boot/head.o init/main.o \
		$(ARCHIVES) $(DRIVERS) $(MATH) $(LIBS)
	@$(LD) $(LDFLAGS) boot/head.o init/main.o \
	$(ARCHIVES) \
	$(DRIVERS) \
	$(MATH) \
	$(LIBS) \
	-o tools/system
	@nm tools/system | grep -v '\(compiled\)\|\(\.o$$\)\|\( [aU] \)\|\(\.\.ng$$\)\|\(LASH[RL]DI\)'| sort > System.map

# 子目录编译规则
kernel/math/math.a:
	@$(MAKE) -C kernel/math

kernel/blk_drv/blk_drv.a:
	@$(MAKE) -C kernel/blk_drv

kernel/chr_drv/chr_drv.a:
	@$(MAKE) -C kernel/chr_drv

kernel/kernel.o:
	@$(MAKE) -C kernel

mm/mm.o:
	@$(MAKE) -C mm

fs/fs.o:
	@$(MAKE) -C fs

lib/lib.a:
	@$(MAKE) -C lib

boot/setup: boot/setup.s
	@$(MAKE) setup -C boot

boot/bootsect: boot/bootsect.s
	@$(MAKE) bootsect -C boot

# 计算系统大小并生成 tmp.s
tmp.s:	boot/bootsect.s tools/system
	@(echo -n "SYSSIZE = (";ls -l tools/system | grep system \
		| cut -c25-31 | tr '\012' ' '; echo "+ 15 ) / 16") > tmp.s
	@cat boot/bootsect.s >> tmp.s

# 清理构建文件
clean:
	@rm -f Image System.map tmp_make core boot/bootsect boot/setup
	@rm -f init/*.o tools/system boot/*.o typescript* info bochsout.txt
	@for i in mm fs kernel lib boot; do $(MAKE) clean -C $$i; done

# 生成构建信息
info:
	@$(MAKE) clean
	@script -q -c "$(MAKE) all"
	@cat typescript | col -bp | grep -E "warning|Error" > info
	@cat info

# 彻底清理（包括标签和索引）
distclean: clean
	@rm -f tag cscope* linux-0.11.* $(CALLTREE)
	@(find tools/calltree-2.3 -name "*.o" | xargs -i rm -f {})
	@$(MAKE) clean -C tools/calltree-2.3

# 备份
backup: clean
	@(cd .. ; tar cf - linux | compress16 - > backup.Z)
	@sync

# 生成依赖关系
dep:
	@sed '/\#\#\# Dependencies/q' < Makefile > tmp_make
	@(for i in init/*.c;do echo -n "init/";$(CPP) -M $$i;done) >> tmp_make
	@cp tmp_make Makefile
	@for i in fs kernel mm; do $(MAKE) dep -C $$i; done

# 生成标签
tag: tags
tags:
	@ctags -R

# 生成 cscope 索引
cscope:
	@cscope -Rbkq

# 在 QEMU 中启动
run:
	@qemu-system-riscv64 \
    	-M virt \
    	-m 256M \
    	-nographic \
    	-smp 1 \
    	-kernel ./Image \
    	-drive file=./Image,if=none,format=raw,id=x0 \
    	-device virtio-blk-device,drive=x0,bus=virtio-mmio-bus.0 \
    	-append "root=/dev/vda rw console=ttyS0" \
    	-display vnc=:0
	# @qemu-system-x86_64 -m 16M -boot a -fda Image -hda $(HDA_IMG) -display vnc=:0

# 在 QEMU 中调试
debug:
	@echo $(OS)
	@qemu-system-x86_64 -m 16M -boot a -fda Image -hda $(HDA_IMG) -display vnc=:0 -s -S

# 生成调用树工具
calltree:
ifeq ($(CALLTREE),)
	@$(MAKE) -C tools/calltree-2.3
endif

# 清理调用树工具
calltree-clean:
	@(find tools/calltree-2.3 -name "*.o" \
	-o -name "calltree" -type f | xargs -i rm -f {})

# 生成调用图
cg: callgraph
callgraph:
	@calltree -b -np -m init/main.c | tools/tree2dotx > linux-0.11.dot
	@dot -Tjpg linux-0.11.dot -o linux-0.11.jpg

# 帮助信息
help:
	@echo "<<<< Linux-0.11 基本帮助信息 >>>"
	@echo ""
	@echo "用法:"
	@echo "     make        -- 生成内核软盘镜像 Image (包含 hda1 上的文件系统)"
	@echo "     make run    -- 在 qemu 中启动内核"
	@echo "     make debug  -- 在 qemu 中调试内核 (gdb 连接端口 1234)"
	@echo "     make disk   -- 生成内核镜像并拷贝到软盘"
	@echo "     make cscope -- 生成 cscope 索引数据库"
	@echo "     make tags   -- 生成 tag 文件"
	@echo "     make cg     -- 生成系统架构的调用图"
	@echo "     make clean  -- 清理目标文件"
	@echo "     make distclean -- 仅保留源代码文件"
	@echo ""
	@echo "注意!:"
	@echo "     * 你需要安装以下基本工具:"
	@echo "          ubuntu|debian, qemu, ctags, cscope, calltree, graphviz "
	@echo "          vim-full, build-essential, hex, dd, gcc 4.3.2..."
	@echo "     * 请小心更改编译选项，这会严重影响编译过程和运行结果。"
	@echo ""
	@echo "作者:"
	@echo "     * 1991, linus write and release the original linux 0.95(linux 0.11)."
	@echo "     * 2005, jiong.zhao<gohigh@sh163.net> release a new version "
	@echo "     which can be used in RedHat 9 along with the book 'Explaining "
	@echo "     Linux-0.11 Completly', and he build a site http://www.oldlinux.org"
	@echo "     * 2008, falcon<wuzhangjin@gmail.com> release a new version which can be"
	@echo "     used in ubuntu|debian 32bit|64bit with gcc 4.3.2, and give some new "
	@echo "     features for experimenting. such as this help info, boot/bootsect.s and"
	@echo "     boot/setup.s with AT&T rewritting, porting to gcc 4.3.2 :-)"
	@echo ""
	@echo "<<<Be Happy To Play With It :-)>>>"

### Dependencies:
init/main.o: init/main.c include/unistd.h include/sys/stat.h \
  include/sys/types.h include/sys/times.h include/sys/utsname.h \
  include/utime.h include/time.h include/linux/tty.h include/termios.h \
  include/linux/sched.h include/linux/head.h include/linux/fs.h \
  include/linux/mm.h include/signal.h include/asm/system.h \
  include/asm/io.h include/stddef.h include/stdarg.h include/fcntl.h
