/*
 *  linux/lib/string.c
 *
 *  (C) 1991  Linus Torvalds
 */

#define __LIBRARY__
#include <string.h>

char * strcpy(char * dest,const char *src)
{
    char *tmp = dest;
    while ((*dest++ = *src++) != '\0')
        /* nothing */;
    return tmp;
}

char * strncpy(char * dest,const char *src,int count)
{
    char *tmp = dest;
    while (count) {
        if ((*tmp = *src) != 0) src++;
        tmp++;
        count--;
    }
    return dest;
}

char * strcat(char * dest,const char * src)
{
    char *tmp = dest;
    while (*dest)
        dest++;
    while ((*dest++ = *src++) != '\0')
        ;
    return tmp;
}

char * strncat(char * dest,const char * src,int count)
{
    char *tmp = dest;
    if (count) {
        while (*dest)
            dest++;
        while ((*dest++ = *src++) != 0) {
            if (--count == 0) {
                *dest = '\0';
                break;
            }
        }
    }
    return tmp;
}

int strcmp(const char * cs,const char * ct)
{
    unsigned char c1, c2;
    while (1) {
        c1 = *cs++;
        c2 = *ct++;
        if (c1 != c2)
            return c1 < c2 ? -1 : 1;
        if (!c1)
            break;
    }
    return 0;
}

int strncmp(const char * cs,const char * ct,int count)
{
    unsigned char c1, c2;
    while (count) {
        c1 = *cs++;
        c2 = *ct++;
        if (c1 != c2)
            return c1 < c2 ? -1 : 1;
        if (!c1)
            break;
        count--;
    }
    return 0;
}

char * strchr(const char * s,char c)
{
    for (; *s != (char)c; ++s)
        if (*s == '\0')
            return NULL;
    return (char *)s;
}

char * strrchr(const char * s,char c)
{
    const char *p = s + strlen(s);
    do {
        if (*p == (char)c)
            return (char *)p;
    } while (--p >= s);
    return NULL;
}

int strspn(const char * cs, const char * ct)
{
    const char *p;
    const char *a;
    int count = 0;
    for (p = cs; *p != '\0'; ++p) {
        for (a = ct; *a != '\0'; ++a) {
            if (*p == *a)
                break;
        }
        if (*a == '\0')
            return count;
        ++count;
    }
    return count;
}

int strcspn(const char * cs, const char * ct)
{
    const char *p;
    const char *a;
    int count = 0;
    for (p = cs; *p != '\0'; ++p) {
        for (a = ct; *a != '\0'; ++a) {
            if (*p == *a)
                return count;
        }
        ++count;
    }
    return count;
}

char * strpbrk(const char * cs,const char * ct)
{
    const char *sc1, *sc2;
    for (sc1 = cs; *sc1 != '\0'; ++sc1) {
        for (sc2 = ct; *sc2 != '\0'; ++sc2) {
            if (*sc1 == *sc2)
                return (char *)sc1;
        }
    }
    return NULL;
}

char * strstr(const char * cs,const char * ct)
{
    int len = strlen(ct);
    if (len == 0) return (char *)cs;
    while (*cs) {
        if (strncmp(cs, ct, len) == 0)
            return (char *)cs;
        cs++;
    }
    return NULL;
}

int strlen(const char * s)
{
    const char *sc;
    for (sc = s; *sc != '\0'; ++sc)
        /* nothing */;
    return sc - s;
}

char * strtok(char * s,const char * ct)
{
    char *sbegin, *send;
    static char *ssave = NULL;
    
    sbegin = s ? s : ssave;
    if (!sbegin) {
        return NULL;
    }
    sbegin += strspn(sbegin, ct);
    if (*sbegin == '\0') {
        ssave = NULL;
        return NULL;
    }
    send = strpbrk(sbegin, ct);
    if (send && *send != '\0')
        *send++ = '\0';
    ssave = send;
    return sbegin;
}

void * memcpy(void * dest,const void * src, int n)
{
    char *d = dest;
    const char *s = src;
    while (n--)
        *d++ = *s++;
    return dest;
}

void * memmove(void * dest,const void * src, int n)
{
    char *d = dest;
    const char *s = src;
    if (d < s) {
        while (n--)
            *d++ = *s++;
    } else {
        d += n;
        s += n;
        while (n--)
            *--d = *--s;
    }
    return dest;
}

int memcmp(const void * cs,const void * ct,int count)
{
    const unsigned char *su1, *su2;
    int res = 0;
    for (su1 = cs, su2 = ct; 0 < count; ++su1, ++su2, count--)
        if ((res = *su1 - *su2) != 0)
            break;
    return res;
}

void * memchr(const void * cs,char c,int count)
{
    const unsigned char *p = cs;
    while (count-- > 0) {
        if (*p == (unsigned char)c)
            return (void *)p;
        p++;
    }
    return NULL;
}

void * memset(void * s,char c,int count)
{
    char *xs = s;
    while (count--)
        *xs++ = c;
    return s;
}
