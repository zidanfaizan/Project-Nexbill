<?php

namespace App\Services;

use App\Models\Category;
use App\Models\User;
use Illuminate\Database\Eloquent\Collection;

class CategoryService
{
    /**
     * Mengambil seluruh kategori milik user dengan opsi filter type.
     */
    public function getUserCategories(User $user, ?string $type = null): Collection
    {
        $query = Category::where('user_id', $user->id);

        if ($type) {
            $query->where('type', $type);
        }

        return $query->orderBy('name')->get();
    }

    /**
     * Membuat kategori baru untuk user.
     */
    public function createCategory(User $user, array $data): Category
    {
        return Category::create([
            'user_id' => $user->id,
            'name' => $data['name'],
            'type' => $data['type'],
            'icon' => $data['icon'] ?? 'folder',
            'color' => $data['color'] ?? '#2563EB',
        ]);
    }

    /**
     * Memperbarui kategori.
     */
    public function updateCategory(Category $category, array $data): Category
    {
        $category->update($data);
        return $category;
    }

    /**
     * Menghapus kategori secara soft delete.
     */
    public function deleteCategory(Category $category): void
    {
        $category->delete();
    }
}
