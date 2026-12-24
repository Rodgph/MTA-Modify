/*****************************************************************************
 *
 *  PROJECT:     Multi Theft Auto
 *  LICENSE:     See LICENSE in the top level directory
 *  FILE:        Client/core/Core.cpp
 *  PURPOSE:     Core library entry point
 *
 *  Multi Theft Auto is available from https://multitheftauto.com/
 *
 *****************************************************************************/

#include "StdInc.h"
#include <algorithm>
#include <filesystem>
#include <fstream>
#include <vector>
#include <version.h>
#define DECLARE_PROFILER_SECTION_Core
#include "profiler/SharedUtil.Profiler.h"
#define UTF8_FILE_HOOKS_PERSONALITY_Core
#include "SharedUtil.Win32Utf8FileHooks.hpp"
#include "SharedUtil.Memory.h"

#define CORE_API extern "C" __declspec(dllexport)

namespace fs = std::filesystem;

CCore*         g_pCore = NULL;
CGraphics*     g_pGraphics = NULL;
CLocalization* g_pLocalization = NULL;

HINSTANCE g_hModule = NULL;

fs::path g_gtaDirectory;
fs::path g_mtaDirectory;

BOOL WINAPI DllMain(HINSTANCE dll, DWORD reason, LPVOID)
{
    if (reason == DLL_PROCESS_ATTACH)
    {
        g_hModule = dll;
        DisableThreadLibraryCalls(dll);
        AddUtf8FileHooks();
    }
    else if (reason == DLL_PROCESS_DETACH)
    {
        RemoveUtf8FileHooks();

        if (IsGTAProcess())
        {
            // For now, ExitProcess if any destruction is attempted (or we'll crash)
            ExitProcess(0);

            if (g_pCore)
            {
                AddReportLog(7102, "Core - PROCESS_DETACH");

                delete g_pCore;
                g_pCore = nullptr;
            }
        }
    }

    return TRUE;
}

CORE_API void SetMTADirectory(const wchar_t* path, size_t length)
{
    if (!g_mtaDirectory.empty() || !path || !path[0] || !length)
        return;

    g_mtaDirectory.assign(std::wstring_view{path, length});
}

CORE_API void SetGTADirectory(const wchar_t* path, size_t length)
{
    if (!g_gtaDirectory.empty() || !path || !path[0] || !length)
        return;

    g_gtaDirectory.assign(std::wstring_view{path, length});
}

#if MTASA_VERSION_TYPE == VERSION_TYPE_CUSTOM
// Only an explicit local launch may opt into native code. Never discover plugins
// in the game directory, downloaded resources or the current working directory.
static void LoadLocalAsiPlugins()
{
    wchar_t optIn[2]{};
    if (GetEnvironmentVariableW(L"EMI_ASI", optIn, 2) != 1 || optIn[0] != L'1')
        return;

    const auto folder = g_mtaDirectory / L"asi";
    if (!folder.is_absolute())
        return;
    const DWORD attributes = GetFileAttributesW(folder.c_str());
    if (attributes == INVALID_FILE_ATTRIBUTES || (attributes & FILE_ATTRIBUTE_REPARSE_POINT))
        return;
    std::ofstream log(folder / L"loader.log", std::ios::trunc);
    if (!log)
        return;

    std::error_code ec;
    const auto      original = fs::current_path(ec);
    if (ec)
        return;

    // Snapshot before loading: a plugin can create files during initialization.
    // Scan only the top level so moving a plugin into a subfolder disables it.
    std::vector<fs::path> plugins;
    for (fs::directory_iterator it(folder, ec), end; !ec && it != end; it.increment(ec))
    {
        if (_wcsicmp(it->path().extension().c_str(), L".asi") == 0)
            plugins.push_back(it->path());
    }
    if (ec)
    {
        log << "Directory scan failed: " << ec.value() << std::endl;
        return;
    }
    std::sort(plugins.begin(), plugins.end(),
              [](const fs::path& a, const fs::path& b)
              {
                  const int order = _wcsicmp(a.c_str(), b.c_str());
                  return order == 0 ? a < b : order < 0;
              });
    log << "ASI auto-discovery" << std::endl;
    for (const auto& plugin : plugins)
    {
        const DWORD flags = GetFileAttributesW(plugin.c_str());
        if (flags == INVALID_FILE_ATTRIBUTES || (flags & (FILE_ATTRIBUTE_DIRECTORY | FILE_ATTRIBUTE_REPARSE_POINT)))
            continue;
        const auto        utf8 = plugin.filename().u8string();
        const std::string name(reinterpret_cast<const char*>(utf8.data()), utf8.size());
        // Legacy ASIs open their INI relative to startup. Restore GTA's directory
        // immediately afterwards and keep the module alive for the process lifetime.
        log << "Loading: " << name << std::endl;
        if (!SetCurrentDirectoryW(folder.c_str()))
            return;
        HMODULE module =
            LoadLibraryExW(plugin.c_str(), nullptr, LOAD_LIBRARY_SEARCH_DLL_LOAD_DIR | LOAD_LIBRARY_SEARCH_SYSTEM32 | LOAD_LIBRARY_SEARCH_APPLICATION_DIR);
        const DWORD error = module ? ERROR_SUCCESS : GetLastError();
        if (!SetCurrentDirectoryW(original.c_str()))
        {
            log << "Failed to restore working directory" << std::endl;
            return;
        }
        if (module)
            log << "Loaded: " << name << std::endl;
        else
            log << "Failed: " << name << " Win32=" << error << std::endl;
    }
}
#endif

CORE_API int InitializeCore()
{
    if (g_pCore)
        return 1;

    if (!IsGTAProcess())
        return 2;

    if (g_mtaDirectory.empty())
        return 3;

    if (g_gtaDirectory.empty())
        return 4;

    // Group our processes and windows under a single taskbar button
    SetCurrentProcessExplicitAppUserModelID(L"Multi Theft Auto " MTA_STR(MTASA_VERSION_MAJOR) L"." MTA_STR(MTASA_VERSION_MINOR));

    WriteDebugEvent(SString("ModuleFileName: %s", *GetLaunchPathFilename()));

    SetMemoryAllocationFailureHandler();

#if MTASA_VERSION_TYPE == VERSION_TYPE_CUSTOM
    LoadLocalAsiPlugins();
#endif
    g_pCore = new CCore();
    return 0;
}
