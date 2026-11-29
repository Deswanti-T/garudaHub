<?php

namespace App\Http\Controllers;

use App\Models\Project;
use App\Models\Rating;
use Illuminate\Http\Request;

class RatingController extends Controller
{
    public function store(Request $request, Project $project)
    {
        abort_unless($project->client_id === auth()->id(), 403);

        $winner = $project->bids()->where('is_winner', true)->first();
        abort_unless($winner, 422, 'Proyek belum punya pemenang.');

        $data = $request->validate([
            'nilai'  => 'required|integer|between:1,5',
            'ulasan' => 'nullable|string|max:500',
        ]);

        Rating::updateOrCreate(
            ['project_id' => $project->id],
            $data + [
                'developer_id' => $winner->developer_id,
                'client_id'    => auth()->id(),
            ]
        );

        return redirect()->route('projects.show', $project);
    }
}