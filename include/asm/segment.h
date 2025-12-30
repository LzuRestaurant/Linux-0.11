#ifndef _ASM_SEGMENT_H
#define _ASM_SEGMENT_H

static inline unsigned char get_fs_byte(const char * addr)
{
    return *addr;
}

static inline unsigned short get_fs_word(const unsigned short *addr)
{
    return *addr;
}

static inline unsigned long get_fs_long(const unsigned long *addr)
{
    return *addr;
}

static inline void put_fs_byte(char val,char *addr)
{
    *addr = val;
}

static inline void put_fs_word(short val,short * addr)
{
    *addr = val;
}

static inline void put_fs_long(unsigned long val,unsigned long * addr)
{
    *addr = val;
}

static inline unsigned long get_ds(void) { return 0; }
static inline unsigned long get_fs(void) { return 0; }
static inline void set_fs(unsigned long val) { }

#endif
