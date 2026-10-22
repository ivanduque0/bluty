#include <stdlib.h>

#include "unity.h"

void app_main(void)
{
    UNITY_BEGIN();
    unity_run_all_tests();
    // On the linux target the FreeRTOS scheduler keeps running after app_main: exit with the result.
    exit(UNITY_END());
}
